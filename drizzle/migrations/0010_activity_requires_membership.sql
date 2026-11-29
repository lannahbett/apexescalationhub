DROP POLICY IF EXISTS "Teammates log their own activity" ON public.board_activity;
CREATE POLICY "Teammates log their own activity" ON public.board_activity FOR INSERT TO authenticated
WITH CHECK (public.is_board_member() AND actor_sub = (auth.jwt() ->> 'sub'));