BEGIN;

-- Supabase Auth owns password hashes; never keep a second password hash in app data.
ALTER TABLE public.customers DROP COLUMN IF EXISTS password_hash;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS login_phone text UNIQUE;

CREATE TABLE IF NOT EXISTS public.customer_identifier_reservations (
    reservation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_identifier text NOT NULL UNIQUE
        CHECK (customer_identifier ~ '^[0-9][A-Z][0-9]{2}$'),
    created_at timestamptz NOT NULL DEFAULT now(),
    expires_at timestamptz NOT NULL DEFAULT (now() + interval '15 minutes')
);

CREATE TABLE IF NOT EXISTS public.auth_rate_limit_buckets (
    key_hash text PRIMARY KEY CHECK (key_hash ~ '^[a-f0-9]{64}$'),
    window_started_at timestamptz NOT NULL,
    attempt_count integer NOT NULL CHECK (attempt_count > 0),
    expires_at timestamptz NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_auth_rate_limit_buckets_expires_at
    ON public.auth_rate_limit_buckets (expires_at);

ALTER TABLE public.customer_identifier_reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auth_rate_limit_buckets ENABLE ROW LEVEL SECURITY;

-- Atomic, short-lived reservation prevents concurrent signups from receiving the same ID.
CREATE OR REPLACE FUNCTION public.reserve_customer_identifier()
RETURNS TABLE (reservation_id uuid, customer_identifier text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_identifier text;
    v_reservation_id uuid;
    v_attempt integer;
    v_used_count integer;
    v_warning_threshold numeric := 0.80;
BEGIN
    PERFORM pg_advisory_xact_lock(62617519);

    DELETE FROM public.customer_identifier_reservations AS reservations
    WHERE reservations.expires_at <= now();

    SELECT COALESCE((settings.value ->> 'value')::numeric, 0.80)
    INTO v_warning_threshold
    FROM public.settings AS settings
    WHERE settings.key = 'customer_identifier_warning_threshold';

    v_warning_threshold := COALESCE(v_warning_threshold, 0.80);

    FOR v_attempt IN 1..100 LOOP
        v_identifier := floor(random() * 10)::integer::text
            || chr(65 + floor(random() * 26)::integer)
            || lpad(floor(random() * 100)::integer::text, 2, '0');

        IF NOT EXISTS (
            SELECT 1 FROM public.customers AS customers
            WHERE customers.customer_identifier = v_identifier
        ) AND NOT EXISTS (
            SELECT 1 FROM public.customer_identifier_reservations AS reservations
            WHERE reservations.customer_identifier = v_identifier
        ) THEN
            v_reservation_id := gen_random_uuid();
            INSERT INTO public.customer_identifier_reservations (
                reservation_id,
                customer_identifier
            ) VALUES (
                v_reservation_id,
                v_identifier
            );
            EXIT;
        END IF;
    END LOOP;

    IF v_reservation_id IS NULL THEN
        RAISE EXCEPTION 'CUSTOMER_IDENTIFIER_CAPACITY_REACHED';
    END IF;

    SELECT
        (SELECT count(*) FROM public.customers)
        + (SELECT count(*) FROM public.customer_identifier_reservations
           WHERE expires_at > now())
    INTO v_used_count;

    IF v_used_count::numeric / 26000 >= v_warning_threshold
       AND NOT EXISTS (
           SELECT 1 FROM public.alerts AS alerts
           WHERE alerts.alert_type = 'customer_identifier_capacity'
             AND alerts.status = 'open'
       ) THEN
        INSERT INTO public.alerts (alert_type, message)
        VALUES (
            'customer_identifier_capacity',
            'Le nombre d’identifiants clients disponibles approche de sa limite.'
        );
    END IF;

    RETURN QUERY SELECT v_reservation_id, v_identifier;
END;
$$;

CREATE OR REPLACE FUNCTION public.release_customer_identifier(p_reservation_id uuid)
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    DELETE FROM public.customer_identifier_reservations
    WHERE reservation_id = p_reservation_id;
$$;

-- The caller supplies HMAC-SHA256 hashes, never raw IP addresses or phone numbers.
CREATE OR REPLACE FUNCTION public.consume_auth_rate_limit(
    p_key_hashes text[],
    p_attempt_limit integer,
    p_window_seconds integer
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_key text;
    v_count integer;
    v_cutoff timestamptz;
BEGIN
    IF p_attempt_limit < 1 OR p_attempt_limit > 100
       OR p_window_seconds < 1 OR p_window_seconds > 86400
       OR p_key_hashes IS NULL OR cardinality(p_key_hashes) = 0 THEN
        RAISE EXCEPTION 'INVALID_RATE_LIMIT_CONFIGURATION';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM unnest(p_key_hashes) AS keys(key_hash)
        WHERE keys.key_hash !~ '^[a-f0-9]{64}$'
    ) THEN
        RAISE EXCEPTION 'INVALID_RATE_LIMIT_KEY';
    END IF;

    v_cutoff := now() - make_interval(secs => p_window_seconds::double precision);

    DELETE FROM public.auth_rate_limit_buckets
    WHERE expires_at <= now();

    FOR v_key IN
        SELECT DISTINCT keys.key_hash
        FROM unnest(p_key_hashes) AS keys(key_hash)
        ORDER BY keys.key_hash
    LOOP
        PERFORM pg_advisory_xact_lock(hashtextextended(v_key, 0));

        INSERT INTO public.auth_rate_limit_buckets (
            key_hash,
            window_started_at,
            attempt_count,
            expires_at
        ) VALUES (
            v_key,
            now(),
            1,
            now() + make_interval(secs => p_window_seconds::double precision)
        )
        ON CONFLICT (key_hash) DO UPDATE
        SET window_started_at = CASE
                WHEN public.auth_rate_limit_buckets.window_started_at <= v_cutoff
                    THEN now()
                ELSE public.auth_rate_limit_buckets.window_started_at
            END,
            attempt_count = CASE
                WHEN public.auth_rate_limit_buckets.window_started_at <= v_cutoff
                    THEN 1
                ELSE public.auth_rate_limit_buckets.attempt_count + 1
            END,
            expires_at = CASE
                WHEN public.auth_rate_limit_buckets.window_started_at <= v_cutoff
                    THEN now() + make_interval(secs => p_window_seconds::double precision)
                ELSE public.auth_rate_limit_buckets.expires_at
            END
        RETURNING attempt_count INTO v_count;

        IF v_count > p_attempt_limit THEN
            RETURN false;
        END IF;
    END LOOP;

    RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.reserve_customer_identifier() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.release_customer_identifier(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.consume_auth_rate_limit(text[], integer, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reserve_customer_identifier() TO service_role;
GRANT EXECUTE ON FUNCTION public.release_customer_identifier(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.consume_auth_rate_limit(text[], integer, integer) TO service_role;

INSERT INTO public.settings (key, value)
VALUES
    ('customer_identifier_warning_threshold', '{"value": 0.80}'::jsonb),
    ('customer_signup_rate_limit', '{"value": 5}'::jsonb),
    ('customer_signup_rate_window_seconds', '{"value": 900}'::jsonb)
ON CONFLICT (key) DO NOTHING;

-- RLS is deny-by-default until each feature receives explicit least-privilege policies.
DO $$
DECLARE
    v_table text;
BEGIN
    FOREACH v_table IN ARRAY ARRAY[
        'profiles', 'customers', 'restaurants', 'restaurant_admins', 'drivers',
        'dishes', 'daily_menu_items', 'price_history', 'orders', 'order_items',
        'order_status_transition_rules', 'order_status_history', 'order_modifications',
        'deliveries', 'delivery_attempts', 'delivery_codes', 'payments',
        'payment_verifications', 'refunds', 'ledger_entries', 'settlements',
        'cash_remittances', 'notifications', 'alerts', 'audit_log', 'settings',
        'verification_codes', 'order_status_history_rejections',
        'customer_identifier_reservations', 'auth_rate_limit_buckets'
    ] LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', v_table);
    END LOOP;
END;
$$;

COMMIT;
