BEGIN;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000001',true);
SET LOCAL ROLE authenticated;
DO $$
DECLARE other_id uuid := '00000000-0000-4000-8000-000000000002';
BEGIN
  INSERT INTO public."transaction"(user_id,amount) VALUES (auth.uid(),1);
  INSERT INTO public.budget(user_id,amount,month) VALUES (auth.uid(),1,'2027-01-01');
  BEGIN
    INSERT INTO public."transaction"(user_id,amount) VALUES(other_id,1);
    RAISE EXCEPTION 'Cross-user transaction insert allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.budget(user_id,amount,month) VALUES(other_id,1,'2027-01-01');
    RAISE EXCEPTION 'Cross-user budget insert allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SELECT set_config('request.jwt.claim.sub','',true);
SET LOCAL ROLE anon;
DO $$
BEGIN
  BEGIN
    IF EXISTS (SELECT 1 FROM public."transaction") THEN RAISE EXCEPTION 'Anonymous read allowed'; END IF;
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    IF EXISTS (SELECT 1 FROM public.budget) THEN RAISE EXCEPTION 'Anonymous budget read allowed'; END IF;
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
ROLLBACK;
