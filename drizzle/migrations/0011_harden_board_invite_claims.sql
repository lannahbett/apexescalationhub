CREATE OR REPLACE FUNCTION public.claim_board_membership()
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _sub text := auth.jwt() ->> 'sub';
  _email text;
BEGIN
  IF _sub IS NULL THEN RETURN false; END IF;
  -- Only an address confirmed by the account sign-in system counts; token email claims are never trusted.
  IF coalesce(auth.jwt() ->> 'iss', '') LIKE '%/auth/v1' THEN
    SELECT lower(u.email) INTO _email FROM auth.users u
    WHERE u.id::text = _sub AND u.email_confirmed_at IS NOT NULL AND coalesce(u.is_anonymous, false) = false;
  END IF;
  IF _email = 'judge@apex-evaluator.app' THEN RETURN false; END IF;
  IF EXISTS (SELECT 1 FROM board_members WHERE sub = _sub) THEN RETURN true; END IF;
  IF _email IS NOT NULL AND EXISTS (SELECT 1 FROM board_invites WHERE email = _email) THEN
    INSERT INTO board_members(sub, email) VALUES (_sub, _email);
    DELETE FROM board_invites WHERE email = _email;
    RETURN true;
  END IF;
  RETURN false;
END $$;
REVOKE ALL ON FUNCTION public.claim_board_membership() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.claim_board_membership() TO authenticated;

DROP POLICY IF EXISTS "Teammates invite colleagues" ON public.board_invites;
CREATE POLICY "Teammates invite colleagues" ON public.board_invites FOR INSERT TO authenticated
WITH CHECK (
  public.is_board_member()
  AND added_by = (auth.jwt() ->> 'sub')
  AND email <> 'judge@apex-evaluator.app'
  AND NOT EXISTS (SELECT 1 FROM public.board_members m WHERE lower(m.email) = board_invites.email)
);

CREATE OR REPLACE FUNCTION public.revoke_invites_of_removed_member()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  DELETE FROM board_invites WHERE added_by = OLD.sub OR email = lower(OLD.email);
  RETURN OLD;
END $$;
REVOKE ALL ON FUNCTION public.revoke_invites_of_removed_member() FROM public, anon, authenticated;

DROP TRIGGER IF EXISTS board_members_revoke_invites ON public.board_members;
CREATE TRIGGER board_members_revoke_invites AFTER DELETE ON public.board_members
FOR EACH ROW EXECUTE FUNCTION public.revoke_invites_of_removed_member();