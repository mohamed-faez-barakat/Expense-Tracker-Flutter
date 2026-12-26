-- EXAMPLE ONLY: run in a disposable Supabase project with a compatible schema.
-- Prerequisite: public."transaction".user_id is a UUID referencing auth.users.
-- Review existing policies before use: permissive policies combine with OR.
-- The example does not remove or replace existing policies or alter production.
BEGIN;
ALTER TABLE public."transaction" ENABLE ROW LEVEL SECURITY;
CREATE POLICY expense_demo_read_own ON public."transaction"
  FOR SELECT TO authenticated USING ((SELECT auth.uid()) = user_id);
CREATE POLICY expense_demo_insert_own ON public."transaction"
  FOR INSERT TO authenticated WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY expense_demo_update_own ON public."transaction"
  FOR UPDATE TO authenticated USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY expense_demo_delete_own ON public."transaction"
  FOR DELETE TO authenticated USING ((SELECT auth.uid()) = user_id);
COMMIT;
-- Test with independent authenticated users; not with the service-role key.
