-- À exécuter une fois dans Supabase > SQL Editor.
create table public.reponses (
  id uuid primary key default gen_random_uuid(),
  recu_le timestamptz not null default now(),
  consentement boolean not null check (consentement),
  donnees jsonb not null check (jsonb_typeof(donnees) = 'object' and length(donnees::text) < 8000)
);
alter table public.reponses enable row level security;
revoke all on public.reponses from anon, authenticated;
grant insert (consentement, donnees) on public.reponses to anon;
create policy "depot seulement" on public.reponses for insert to anon with check (consentement);

-- Synthèse, visible seulement depuis votre tableau de bord Supabase.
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

-- Une seule réponse par appareil (voir aussi maj-reponse-unique.sql).
alter table public.reponses add column appareil uuid unique;
grant insert (appareil) on public.reponses to anon;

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

-- À lancer au bout de 6 mois :
-- delete from public.reponses where recu_le < now() - interval '6 months';
-- delete from public.testeurs where inscrit_le < current_date - interval '12 months';
