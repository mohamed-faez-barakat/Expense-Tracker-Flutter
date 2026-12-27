-- Run as a database administrator in a disposable Supabase project only.
-- Tests policy definitions on actual staging tables; roll back all test changes.
BEGIN;
-- An administrator inserts fixtures for two disposable users beforehand;
-- provide their UUIDs and one existing transaction and budget per user.
-- psql -v user_a=UUID -v user_b=UUID -f supabase/tests/owner-isolation.sql
SELECT set_config('request.jwt.claim.sub', :'user_a', true);
SELECT set_config('request.jwt.claims', json_build_object('sub', :'user_a', 'role', 'authenticated')::text, true);
SELECT set_config('test.other_user', :'user_b', true);
SET LOCAL ROLE authenticated;
DO $$
DECLARE affected integer;
DECLARE other_user uuid := current_setting('test.other_user')::uuid;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public."transaction" WHERE user_id = auth.uid()) THEN
    RAISE EXCEPTION 'Missing own fixture; cannot verify transaction access';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.budget WHERE user_id = auth.uid()) THEN
    RAISE EXCEPTION 'Missing own fixture; cannot verify budget access';
  END IF;
  IF EXISTS (SELECT 1 FROM public."transaction" WHERE user_id = other_user)
    OR EXISTS (SELECT 1 FROM public.budget WHERE user_id = other_user) THEN
    RAISE EXCEPTION 'Other user data is visible';
  END IF;
  UPDATE public."transaction" SET amount = amount WHERE user_id = other_user;
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN RAISE EXCEPTION 'Cross-user transaction update'; END IF;
  DELETE FROM public."transaction" WHERE user_id = other_user;
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN RAISE EXCEPTION 'Cross-user transaction delete'; END IF;
  UPDATE public.budget SET amount = amount WHERE user_id = other_user;
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN RAISE EXCEPTION 'Cross-user budget update'; END IF;
  DELETE FROM public.budget WHERE user_id = other_user;
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN RAISE EXCEPTION 'Cross-user budget delete'; END IF;
  BEGIN
    UPDATE public."transaction" SET user_id = other_user WHERE user_id = auth.uid();
    RAISE EXCEPTION 'Transaction owner change was permitted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    UPDATE public.budget SET user_id = other_user WHERE user_id = auth.uid();
    RAISE EXCEPTION 'Budget owner change was permitted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
ROLLBACK;
