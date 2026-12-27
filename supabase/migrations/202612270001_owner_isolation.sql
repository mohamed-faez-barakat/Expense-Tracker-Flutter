-- Apply to a disposable/staging Supabase database first.
-- Requires UUID user_id on both tables and existing application grants.
-- Restrictive policies guard against pre-existing permissive policies.
BEGIN;
ALTER TABLE public."transaction" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budget ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY['transaction', 'budget'] LOOP
    EXECUTE format('DROP POLICY IF EXISTS expense_owner_guard ON public.%I', table_name);
    EXECUTE format('DROP POLICY IF EXISTS expense_owner_access ON public.%I', table_name);
    EXECUTE format('CREATE POLICY expense_owner_guard ON public.%I AS RESTRICTIVE FOR ALL TO PUBLIC USING (auth.uid() IS NOT NULL AND auth.uid() = user_id) WITH CHECK (auth.uid() IS NOT NULL AND auth.uid() = user_id)', table_name);
    EXECUTE format('CREATE POLICY expense_owner_access ON public.%I AS PERMISSIVE FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)', table_name);
    EXECUTE format('REVOKE ALL ON public.%I FROM anon', table_name);
  END LOOP;
END $$;
COMMIT;
