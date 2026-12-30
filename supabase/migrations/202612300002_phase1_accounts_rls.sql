-- Phase 1: accounts, roles, soft state and RLS

CREATE OR REPLACE FUNCTION public.current_profile_role()
RETURNS user_role
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT role FROM public.profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$ SELECT COALESCE(public.current_profile_role() = 'admin', false); $$;

CREATE OR REPLACE FUNCTION public.is_restaurant_admin(p_restaurant_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.restaurant_admins
        WHERE profile_id = auth.uid() AND restaurant_id = p_restaurant_id
    );
$$;

CREATE OR REPLACE FUNCTION public.is_driver()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$ SELECT COALESCE(public.current_profile_role() = 'driver', false); $$;

CREATE OR REPLACE FUNCTION public.is_customer()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$ SELECT COALESCE(public.current_profile_role() = 'customer', false); $$;

CREATE OR REPLACE FUNCTION public.generate_customer_identifier()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    candidate text;
BEGIN
    FOR _attempt IN 1..100 LOOP
        candidate := floor(random() * 10)::int::text
            || chr(65 + floor(random() * 26)::int)
            || lpad(floor(random() * 100)::int::text, 2, '0');
        IF NOT EXISTS (SELECT 1 FROM public.customers WHERE customer_identifier = candidate) THEN
            RETURN candidate;
        END IF;
    END LOOP;
    RAISE EXCEPTION 'Customer identifier pool exhausted';
END;
$$;

CREATE OR REPLACE FUNCTION public.handle_auth_user_created()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    requested_role text := COALESCE(NEW.raw_user_meta_data->>'role', 'customer');
BEGIN
    INSERT INTO public.profiles (id, role, email)
    VALUES (
        NEW.id,
        requested_role::user_role,
        NEW.email
    )
    ON CONFLICT (id) DO UPDATE
        SET email = EXCLUDED.email,
            updated_at = now();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_auth_user_created();

ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;

-- Enable RLS on every application table.
DO $$
DECLARE table_name text;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        'profiles','customers','restaurants','restaurant_admins','drivers','dishes','daily_menu_items',
        'price_history','orders','order_items','order_status_transition_rules','order_status_history',
        'order_modifications','deliveries','delivery_attempts','delivery_codes','payments',
        'payment_verifications','refunds','ledger_entries','settlements','cash_remittances',
        'notifications','alerts','audit_log','settings','verification_codes','order_status_history_rejections'
    ] LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', table_name);
    END LOOP;
END $$;

-- Profiles
CREATE POLICY profiles_self_select ON public.profiles FOR SELECT USING (id = auth.uid() OR public.is_admin());
CREATE POLICY profiles_self_update ON public.profiles FOR UPDATE USING (id = auth.uid() OR public.is_admin()) WITH CHECK (id = auth.uid() OR public.is_admin());

-- Customers
CREATE POLICY customers_self ON public.customers FOR SELECT USING (customer_id = auth.uid() OR public.is_admin());
CREATE POLICY customers_self_update ON public.customers FOR UPDATE USING (customer_id = auth.uid() OR public.is_admin()) WITH CHECK (customer_id = auth.uid() OR public.is_admin());

-- Restaurants and menus
CREATE POLICY restaurants_read ON public.restaurants FOR SELECT USING (true);
CREATE POLICY restaurants_admin_update ON public.restaurants FOR UPDATE USING (public.is_admin() OR public.is_restaurant_admin(id));
CREATE POLICY restaurant_admins_read ON public.restaurant_admins FOR SELECT USING (public.is_admin() OR profile_id = auth.uid());
CREATE POLICY drivers_read ON public.drivers FOR SELECT USING (public.is_admin() OR driver_id = auth.uid());
CREATE POLICY drivers_update ON public.drivers FOR UPDATE USING (public.is_admin() OR driver_id = auth.uid()) WITH CHECK (public.is_admin() OR driver_id = auth.uid());
CREATE POLICY dishes_read ON public.dishes FOR SELECT USING (true);
CREATE POLICY dishes_restaurant_write ON public.dishes FOR ALL USING (public.is_admin() OR public.is_restaurant_admin(restaurant_id)) WITH CHECK (public.is_admin() OR public.is_restaurant_admin(restaurant_id));
CREATE POLICY daily_menu_read ON public.daily_menu_items FOR SELECT USING (true);
CREATE POLICY daily_menu_restaurant_write ON public.daily_menu_items FOR ALL USING (public.is_admin() OR public.is_restaurant_admin(restaurant_id)) WITH CHECK (public.is_admin() OR public.is_restaurant_admin(restaurant_id));
CREATE POLICY price_history_read ON public.price_history FOR SELECT USING (true);

-- Orders and related records
CREATE POLICY orders_customer_select ON public.orders FOR SELECT USING (
    public.is_admin()
    OR customer_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.restaurant_admins ra WHERE ra.profile_id = auth.uid() AND ra.restaurant_id = orders.restaurant_id)
);
CREATE POLICY order_items_scoped ON public.order_items FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_items.order_id AND (
        o.customer_id = auth.uid()
        OR public.is_admin()
        OR EXISTS (SELECT 1 FROM public.restaurant_admins ra WHERE ra.profile_id = auth.uid() AND ra.restaurant_id = o.restaurant_id)
    ))
);
CREATE POLICY order_status_history_scoped ON public.order_status_history FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_status_history.order_id AND (
        o.customer_id = auth.uid()
        OR public.is_admin()
        OR EXISTS (SELECT 1 FROM public.restaurant_admins ra WHERE ra.profile_id = auth.uid() AND ra.restaurant_id = o.restaurant_id)
    ))
);

-- Delivery records: driver or administration only
CREATE POLICY deliveries_driver_admin ON public.deliveries FOR SELECT USING (
    public.is_admin()
    OR driver_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.orders o JOIN public.restaurant_admins ra ON ra.restaurant_id = o.restaurant_id WHERE o.id = deliveries.order_id AND ra.profile_id = auth.uid())
);
CREATE POLICY delivery_attempts_scoped ON public.delivery_attempts FOR SELECT USING (public.is_admin() OR driver_id = auth.uid());
CREATE POLICY delivery_codes_scoped ON public.delivery_codes FOR SELECT USING (
    public.is_admin()
    OR EXISTS (SELECT 1 FROM public.deliveries d WHERE d.id = delivery_codes.delivery_id AND d.driver_id = auth.uid())
);

-- Finance: client-readable only, writes by service role
CREATE POLICY payments_customer_select ON public.payments FOR SELECT USING (
    public.is_admin()
    OR EXISTS (SELECT 1 FROM public.orders o WHERE o.id = payments.order_id AND o.customer_id = auth.uid())
);
CREATE POLICY refunds_customer_select ON public.refunds FOR SELECT USING (
    public.is_admin()
    OR EXISTS (SELECT 1 FROM public.orders o WHERE o.id = refunds.order_id AND o.customer_id = auth.uid())
);
CREATE POLICY settlements_scoped ON public.settlements FOR SELECT USING (
    public.is_admin()
    OR EXISTS (SELECT 1 FROM public.drivers d WHERE d.driver_id = auth.uid() AND d.driver_id = settlements.driver_id)
    OR EXISTS (SELECT 1 FROM public.restaurant_admins ra WHERE ra.profile_id = auth.uid() AND ra.restaurant_id = settlements.restaurant_id)
);
CREATE POLICY cash_remittances_driver ON public.cash_remittances FOR SELECT USING (public.is_admin() OR driver_id = auth.uid());

-- Notifications and alerts
CREATE POLICY notifications_owner ON public.notifications FOR SELECT USING (profile_id = auth.uid() OR public.is_admin());
CREATE POLICY notifications_owner_update ON public.notifications FOR UPDATE USING (profile_id = auth.uid()) WITH CHECK (profile_id = auth.uid());
CREATE POLICY alerts_scoped ON public.alerts FOR SELECT USING (public.is_admin() OR public.is_customer() OR public.is_driver());

-- Audit, ledger and append-only financial records
CREATE POLICY audit_admin_select ON public.audit_log FOR SELECT USING (public.is_admin());
CREATE POLICY ledger_admin_select ON public.ledger_entries FOR SELECT USING (public.is_admin());

-- Settings: limited public read, admin write
CREATE POLICY settings_read ON public.settings FOR SELECT USING (true);
CREATE POLICY settings_admin_update ON public.settings FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Verification codes never readable by users
CREATE POLICY verification_codes_no_user_access ON public.verification_codes FOR SELECT USING (false);

-- Default denials remain in place for tables without a policy. This includes write operations.
