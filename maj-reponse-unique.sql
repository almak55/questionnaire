-- À exécuter une fois si la table existe déjà.
alter table public.reponses add column if not exists appareil uuid unique;
grant insert (appareil) on public.reponses to anon;
notify pgrst, 'reload schema';
