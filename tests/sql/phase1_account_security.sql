BEGIN;

DO $$
DECLARE
    first_reservation record;
    second_reservation record;
    is_allowed boolean;
    enabled_rls_count integer;
    expected_rls_count integer := 30;
    i integer;
BEGIN
    SELECT * INTO first_reservation
    FROM public.reserve_customer_identifier();

    IF first_reservation.customer_identifier !~ '^[0-9][A-Z][0-9]{2}$' THEN
        RAISE EXCEPTION 'Generated customer identifier has an invalid format';
    END IF;

    SELECT * INTO second_reservation
    FROM public.reserve_customer_identifier();

    IF first_reservation.customer_identifier = second_reservation.customer_identifier THEN
        RAISE EXCEPTION 'Concurrent reservations returned a duplicate identifier';
    END IF;

    FOR i IN 1..3 LOOP
        SELECT public.consume_auth_rate_limit(ARRAY[repeat('a', 64)], 3, 900)
        INTO is_allowed;
        IF NOT is_allowed THEN
            RAISE EXCEPTION 'Rate limiter rejected an attempt before the configured limit';
        END IF;
    END LOOP;

    SELECT public.consume_auth_rate_limit(ARRAY[repeat('a', 64)], 3, 900)
    INTO is_allowed;
    IF is_allowed THEN
        RAISE EXCEPTION 'Rate limiter allowed an attempt above the configured limit';
    END IF;

    SELECT count(*) INTO enabled_rls_count
    FROM pg_class AS relations
    JOIN pg_namespace AS namespaces ON namespaces.oid = relations.relnamespace
    WHERE namespaces.nspname = 'public'
      AND relations.relkind = 'r'
      AND relations.relname IN (
          'profiles', 'customers', 'restaurants', 'restaurant_admins', 'drivers',
          'dishes', 'daily_menu_items', 'price_history', 'orders', 'order_items',
          'order_status_transition_rules', 'order_status_history', 'order_modifications',
          'deliveries', 'delivery_attempts', 'delivery_codes', 'payments',
          'payment_verifications', 'refunds', 'ledger_entries', 'settlements',
          'cash_remittances', 'notifications', 'alerts', 'audit_log', 'settings',
          'verification_codes', 'order_status_history_rejections',
          'customer_identifier_reservations', 'auth_rate_limit_buckets'
      )
      AND relations.relrowsecurity;

    IF enabled_rls_count <> expected_rls_count THEN
        RAISE EXCEPTION 'Expected RLS on % tables, found %', expected_rls_count, enabled_rls_count;
    END IF;
END;
$$;

ROLLBACK;
