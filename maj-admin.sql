-- Tableau de bord : lecture et suppression réservées à UN seul compte.
grant select, delete on public.reponses, public.testeurs to authenticated;
drop policy if exists "admin lecture" on public.reponses;
drop policy if exists "admin suppression" on public.reponses;
drop policy if exists "admin lecture" on public.testeurs;
drop policy if exists "admin suppression" on public.testeurs;
create policy "admin lecture" on public.reponses for select to authenticated using ((auth.jwt()->>'email') = 'fidelia77190@gmail.com');
create policy "admin suppression" on public.reponses for delete to authenticated using ((auth.jwt()->>'email') = 'fidelia77190@gmail.com');
create policy "admin lecture" on public.testeurs for select to authenticated using ((auth.jwt()->>'email') = 'fidelia77190@gmail.com');
create policy "admin suppression" on public.testeurs for delete to authenticated using ((auth.jwt()->>'email') = 'fidelia77190@gmail.com');
notify pgrst, 'reload schema';
