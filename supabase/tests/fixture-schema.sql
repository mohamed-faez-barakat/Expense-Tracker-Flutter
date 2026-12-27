-- Run only in CI's disposable PostgreSQL service.
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA auth;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
GRANT USAGE ON SCHEMA auth, public TO anon, authenticated;
CREATE TABLE public."transaction" (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,user_id uuid NOT NULL,amount numeric NOT NULL);
CREATE TABLE public.budget (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,user_id uuid NOT NULL,amount numeric NOT NULL,month date NOT NULL,UNIQUE(user_id,month));
GRANT SELECT,INSERT,UPDATE,DELETE ON public."transaction", public.budget TO anon, authenticated;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA public TO anon,authenticated;
ALTER TABLE public."transaction" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budget ENABLE ROW LEVEL SECURITY;
CREATE POLICY old_permissive ON public."transaction" FOR ALL TO PUBLIC USING (true) WITH CHECK (true);
CREATE POLICY old_permissive ON public.budget FOR ALL TO PUBLIC USING (true) WITH CHECK (true);
INSERT INTO public."transaction"(user_id,amount) VALUES ('00000000-0000-4000-8000-000000000001',12),('00000000-0000-4000-8000-000000000002',23);
INSERT INTO public.budget(user_id,amount,month) VALUES ('00000000-0000-4000-8000-000000000001',100,'2026-12-01'),('00000000-0000-4000-8000-000000000002',200,'2026-12-01');
