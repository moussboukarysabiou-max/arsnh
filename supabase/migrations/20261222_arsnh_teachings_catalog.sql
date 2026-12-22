-- ARSNH — Catalogue complémentaire des 10 enseignements
-- Migration additive : ne modifie ni arsn_h_courses ni les 36 modules existants.
begin;

create table if not exists public.arsnh_teachings (
  id uuid primary key default gen_random_uuid(),
  source_course_id integer not null unique check (source_course_id between 1 and 10),
  slug text not null unique,
  title text not null,
  domain text not null check (domain in ('clinique','fondamentale','sante','recherche')),
  level text not null,
  description text not null,
  source_path text not null default 'enseignements.html',
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.arsnh_teachings enable row level security;

drop policy if exists "arsnh teachings published read" on public.arsnh_teachings;
create policy "arsnh teachings published read"
on public.arsnh_teachings
for select to authenticated
using (published = true or public.arsnh_is_admin());

drop policy if exists "arsnh teachings admin manage" on public.arsnh_teachings;
create policy "arsnh teachings admin manage"
on public.arsnh_teachings
for all to authenticated
using (public.arsnh_is_admin())
with check (public.arsnh_is_admin());

grant select, insert, update, delete on public.arsnh_teachings to authenticated;

insert into public.arsnh_teachings
(source_course_id,slug,title,domain,level,description,source_path,published)
values
(1,'malnutrition-aigue-chronique','Prévention et prise en charge de la malnutrition aiguë et chronique','clinique','Licence · Master · Professionnels','Comprendre les formes de malnutrition, réaliser le dépistage, interpréter les mesures anthropométriques et organiser la prise en charge.','enseignements.html#cours-1',false),
(2,'physiologie-physiopathologie-nutritionnelles','Physiologie et physiopathologie nutritionnelles','fondamentale','Licence · Master · Doctorat','Étudier la digestion, l''absorption, le métabolisme énergétique, les hormones et les mécanismes biologiques des déséquilibres nutritionnels.','enseignements.html#cours-2',false),
(3,'maladies-non-transmissibles-nutrition','Maladies non transmissibles et nutrition','clinique','Licence · Master · Professionnels','Comprendre les liens entre alimentation, diabète, hypertension, maladies cardiovasculaires, cancers et prévention nutritionnelle.','enseignements.html#cours-3',false),
(4,'vih-nutrition','VIH et nutrition','clinique','Licence · Master · Professionnels','Étudier les interactions entre infection par le VIH, immunité, état nutritionnel, traitements antirétroviraux et accompagnement alimentaire.','enseignements.html#cours-4',false),
(5,'tuberculose-nutrition','Tuberculose et nutrition','clinique','Licence · Master · Professionnels','Analyser les interactions entre tuberculose, inflammation, perte pondérale, besoins nutritionnels, traitement et prévention.','enseignements.html#cours-5',false),
(6,'tables-composition-science-aliments','Tables de composition alimentaire et science des aliments','fondamentale','Licence · Master · Doctorat','Maîtriser la lecture des tables de composition, les calculs nutritionnels, la qualité des aliments, la transformation et la sécurité sanitaire.','enseignements.html#cours-6',false),
(7,'nutrition-maternelle-nourrisson-jeune-enfant','Nutrition maternelle, nourrisson et jeune enfant','sante','Licence · Master · Professionnels','Approfondir la nutrition avant et pendant la grossesse, l’allaitement, l’alimentation complémentaire et le développement de l’enfant.','enseignements.html#cours-7',false),
(8,'nutrition-communautaire-sante-publique','Nutrition communautaire et santé publique','sante','Licence · Master · Doctorat','Concevoir, mettre en œuvre et évaluer des interventions nutritionnelles avec les communautés, les services et les décideurs.','enseignements.html#cours-8',false),
(9,'evaluation-nutritionnelle-anthropometrie-dietetique','Évaluation nutritionnelle, anthropométrie et diététique','clinique','Licence · Master · Professionnels','Maîtriser l’entretien nutritionnel, les mesures, les indicateurs, le diagnostic diététique et le suivi des patients.','enseignements.html#cours-9',false),
(10,'methodologie-recherche-biostatistiques-donnees','Méthodologie de recherche, biostatistiques et analyse des données nutritionnelles','recherche','Master · Doctorat · Chercheurs','Construire un protocole scientifique, définir les variables, organiser la collecte, analyser les données et rédiger un rapport rigoureux.','enseignements.html#cours-10',false)
on conflict (source_course_id) do update set
 slug=excluded.slug,
 title=excluded.title,
 domain=excluded.domain,
 level=excluded.level,
 description=excluded.description,
 source_path=excluded.source_path,
 updated_at=now();

commit;
