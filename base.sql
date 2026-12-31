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
create view public.synthese with (security_invoker = true) as
select count(*) as reponses,
  round(100.0 * avg((donnees->>'besoin' = 'Oui')::int)) as pct_besoin,
  round(100.0 * avg((coalesce(donnees->>'trouve','') in ('Oui, avec difficulté','Non'))::int)) as pct_recherche_difficile,
  round(100.0 * avg((donnees->>'competence' = 'Oui')::int)) as pct_competence,
  round(100.0 * avg((donnees->>'signale' = 'Oui')::int)) as pct_accepte_signalement,
  round(100.0 * avg((donnees->>'bluetooth' = 'Oui')::int)) as pct_bluetooth
from public.reponses;
revoke all on public.synthese from anon, authenticated;

-- Une seule réponse par appareil (voir aussi maj-reponse-unique.sql).
alter table public.reponses add column appareil uuid unique;
grant insert (appareil) on public.reponses to anon;

-- À lancer au bout de 6 mois :
-- delete from public.reponses where recu_le < now() - interval '6 months';
