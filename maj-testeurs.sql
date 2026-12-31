-- Testeurs : e-mails séparés des réponses (aucun lien entre les deux tables).
create table if not exists public.testeurs (
  email text primary key check (length(email) <= 254 and email like '%_@_%._%'),
  telephone text not null check (telephone in ('Android','iPhone')),
  consentement boolean not null check (consentement),
  inscrit_le date not null default current_date
);
alter table public.testeurs enable row level security;
revoke all on public.testeurs from anon, authenticated;
grant insert (email, telephone, consentement) on public.testeurs to anon;
drop policy if exists "inscription seulement" on public.testeurs;
create policy "inscription seulement" on public.testeurs for insert to anon with check (consentement);
notify pgrst, 'reload schema';

create or replace view public.synthese with (security_invoker = true) as
select count(*) as reponses,
  round(100.0 * avg((donnees->>'besoin' = 'Oui')::int)) as pct_besoin,
  round(100.0 * avg((coalesce(donnees->>'trouve','') in ('Oui, avec difficulté','Non'))::int)) as pct_recherche_difficile,
  round(100.0 * avg((donnees->>'competence' = 'Oui')::int)) as pct_competence,
  round(100.0 * avg((donnees->>'signale' = 'Oui')::int)) as pct_accepte_signalement,
  round(100.0 * avg((donnees->>'bluetooth' = 'Oui')::int)) as pct_bluetooth,
  round(100.0 * avg((donnees->>'installer' = 'Oui')::int)) as pct_installer
from public.reponses;
revoke all on public.synthese from anon, authenticated;
