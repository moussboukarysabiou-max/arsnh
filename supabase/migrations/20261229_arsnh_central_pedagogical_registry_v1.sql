-- ARSNH — Référentiel central des contenus pédagogiques v1.0
-- Migration additive : aucune suppression, aucune modification des inscriptions,
-- tentatives, validations, certificats ou progressions historiques.
-- Les contenus sont créés non publiés. La publication reste une décision de la Direction.
begin;

create table if not exists public.arsnh_content_registry (
  content_id text primary key,
  title text not null,
  content_type text not null check (content_type in ('module','enseignement_complementaire','legacy_page')),
  track text not null,
  domain text,
  course_code text,
  source_path text,
  content_status text not null default 'in_preparation',
  portal_status text not null default 'not_integrated',
  assessment_status text not null default 'not_verified',
  published boolean not null default false,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (content_id ~ '^(M[0-9]{2}|SUP[0-9]{2}|PS[0-9]{2}|TCH-[0-9]{2}|LEG-NUT-[0-9]{2})$')
);

create index if not exists arsn_h_content_registry_track_idx
  on public.arsnh_content_registry(track, content_type);
create index if not exists arsn_h_content_registry_published_idx
  on public.arsnh_content_registry(published, content_type);

alter table public.arsnh_content_registry enable row level security;

drop policy if exists "ARSNH content registry published read" on public.arsnh_content_registry;
create policy "ARSNH content registry published read"
on public.arsnh_content_registry for select to authenticated
using (published = true or public.arsnh_is_admin());

drop policy if exists "ARSNH content registry admin manage" on public.arsnh_content_registry;
create policy "ARSNH content registry admin manage"
on public.arsnh_content_registry for all to authenticated
using (public.arsnh_is_admin())
with check (public.arsnh_is_admin());

grant select, insert, update, delete on public.arsnh_content_registry to authenticated;

insert into public.arsnh_content_registry
(content_id,title,content_type,track,domain,course_code,source_path,content_status,portal_status,assessment_status,published,metadata)
values
('M01','Fondements scientifiques de la nutrition humaine','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M02','Biochimie nutritionnelle et métabolisme','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M03','Physiologie de la digestion et de l’absorption intestinale','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M04','Métabolisme énergétique et régulation hormonale','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M05','Micronutriments : vitamines, minéraux et oligoéléments','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M06','Besoins nutritionnels et références nutritionnelles','module','programme_principal','A','ARSNH-A','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M07','Composition chimique et valeur nutritionnelle des aliments','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M08','Chimie et biochimie des aliments','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M09','Technologie et transformation des aliments','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M10','Hygiène alimentaire et sécurité sanitaire des aliments','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M11','Microbiologie alimentaire et conservation','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M12','Toxicologie alimentaire et environnementale','module','programme_principal','B','ARSNH-B','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M13','Nutrition préconceptionnelle et nutrition maternelle','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M14','Nutrition pendant la grossesse et l’allaitement','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M15','Nutrition du nourrisson et alimentation du jeune enfant','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M16','Nutrition de l’enfant et de l’adolescent','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M17','Nutrition de l’adulte et de la personne âgée','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M18','Nutrition, activité physique et sport','module','programme_principal','C','ARSNH-C','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M19','Évaluation de l’état nutritionnel','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M20','Diététique générale et planification alimentaire','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M21','Nutrition clinique et prise en charge diététique','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M22','Nutrition et maladies métaboliques et cardiovasculaires','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M23','Nutrition et pathologies digestives, rénales et hépatiques','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M24','Nutrition hospitalière, dénutrition et soins nutritionnels','module','programme_principal','D','ARSNH-D','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M25','Épidémiologie nutritionnelle','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M26','Malnutrition : dénutrition, carences et surcharge pondérale','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M27','Sécurité alimentaire, systèmes alimentaires et nutrition','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M28','Surveillance nutritionnelle et systèmes d’information','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M29','Programmes, politiques et interventions en nutrition','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M30','Promotion de la santé, éducation nutritionnelle et changement de comportement','module','programme_principal','E','ARSNH-E','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M31','Méthodologie de recherche scientifique','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M32','Biostatistique appliquée à la nutrition','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M33','Échantillonnage, enquêtes et méthodes de collecte des données','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M34','Gestion, nettoyage et analyse des données nutritionnelles','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M35','Outils numériques et intelligence artificielle appliqués à la nutrition','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('M36','Rédaction scientifique, Zotero, publication et intégrité scientifique','module','programme_principal','F','ARSNH-F','formations.html','page_available','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP01','Prévention et prise en charge de la malnutrition aiguë et chronique','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP02','Physiologie et physiopathologie nutritionnelles','module','modules_complementaires',NULL,'ARSNH-A',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP03','Maladies non transmissibles et nutrition','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP04','VIH et nutrition','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP05','Tuberculose et nutrition','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP06','Tables de composition alimentaire et science des aliments','module','modules_complementaires',NULL,'ARSNH-B',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP07','Nutrition maternelle, nourrisson et jeune enfant','module','modules_complementaires',NULL,'ARSNH-C',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP08','Nutrition communautaire et santé publique','module','modules_complementaires',NULL,'ARSNH-E',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP09','Évaluation nutritionnelle, anthropométrie et diététique','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP10','Méthodologie de recherche, biostatistiques et analyse des données nutritionnelles','module','modules_complementaires',NULL,'ARSNH-F',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP11','Évaluation de l’état nutritionnel','module','modules_complementaires',NULL,'ARSNH-D',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('SUP12','Sécurité alimentaire et nutritionnelle','module','modules_complementaires',NULL,'ARSNH-E',NULL,'database_catalogue_present','draft_in_seed','server_assessment_seeded_draft',false,'{}'::jsonb),
('PS01','Fondements de l''intelligence artificielle','module','intelligence_artificielle',NULL,NULL,'ps01-fondements-ia.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS02','Fondamentaux du Prompt Engineering','module','intelligence_artificielle',NULL,NULL,'ps02-fondamentaux-prompt-engineering.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS03','Architecture des prompts professionnels','module','intelligence_artificielle',NULL,NULL,'ps03-architecture-prompts-professionnels.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS04','Contexte, raisonnement assisté et tâches complexes','module','intelligence_artificielle',NULL,NULL,'ps04-contexte-taches-complexes.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS05','Prompt Skills avancés et workflows','module','intelligence_artificielle',NULL,NULL,'ps05-workflows-ia-avances.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS06','IA pour apprendre, enseigner et former','module','intelligence_artificielle',NULL,NULL,'ps06-ia-formation-enseignement.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS07','IA et recherche scientifique','module','intelligence_artificielle',NULL,NULL,'ps07-ia-recherche-scientifique.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS08','IA, entrepreneuriat et gestion','module','intelligence_artificielle',NULL,NULL,'ps08-ia-entrepreneuriat-gestion.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS09','IA, santé, nutrition et développement','module','intelligence_artificielle',NULL,NULL,'ps09-ia-sante-nutrition-developpement.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS10','IA, données, Excel et statistiques','module','intelligence_artificielle',NULL,NULL,'ps10-ia-donnees-excel-statistiques.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS11','IA, création numérique et communication','module','intelligence_artificielle',NULL,NULL,'ps11-ia-creation-numerique-communication.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('PS12','Éthique, sécurité et gouvernance de l''IA','module','intelligence_artificielle',NULL,NULL,'ps12-ethique-securite-gouvernance-ia.html','page_available','not_integrated_in_course_portal','browser_quiz_only_server_assessment_not_verified',false,'{}'::jsonb),
('TCH-01','Prévention et prise en charge de la malnutrition aiguë et chronique','enseignement_complementaire','enseignements_complementaires','clinique',NULL,'enseignements.html#malnutrition-aigue-chronique','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','malnutrition-aigue-chronique')),
('TCH-02','Physiologie et physiopathologie nutritionnelles','enseignement_complementaire','enseignements_complementaires','fondamentale',NULL,'enseignements.html#physiologie-physiopathologie-nutritionnelles','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','physiologie-physiopathologie-nutritionnelles')),
('TCH-03','Maladies non transmissibles et nutrition','enseignement_complementaire','enseignements_complementaires','clinique',NULL,'enseignements.html#maladies-non-transmissibles-nutrition','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','maladies-non-transmissibles-nutrition')),
('TCH-04','VIH et nutrition','enseignement_complementaire','enseignements_complementaires','clinique',NULL,'enseignements.html#vih-nutrition','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','vih-nutrition')),
('TCH-05','Tuberculose et nutrition','enseignement_complementaire','enseignements_complementaires','clinique',NULL,'enseignements.html#tuberculose-nutrition','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','tuberculose-nutrition')),
('TCH-06','Tables de composition alimentaire et science des aliments','enseignement_complementaire','enseignements_complementaires','fondamentale',NULL,'enseignements.html#tables-composition-science-aliments','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','tables-composition-science-aliments')),
('TCH-07','Nutrition maternelle, nourrisson et jeune enfant','enseignement_complementaire','enseignements_complementaires','sante',NULL,'enseignements.html#nutrition-maternelle-nourrisson-jeune-enfant','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','nutrition-maternelle-nourrisson-jeune-enfant')),
('TCH-08','Nutrition communautaire et santé publique','enseignement_complementaire','enseignements_complementaires','sante',NULL,'enseignements.html#nutrition-communautaire-sante-publique','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','nutrition-communautaire-sante-publique')),
('TCH-09','Évaluation nutritionnelle, anthropométrie et diététique','enseignement_complementaire','enseignements_complementaires','clinique',NULL,'enseignements.html#evaluation-nutritionnelle-anthropometrie-dietetique','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','evaluation-nutritionnelle-anthropometrie-dietetique')),
('TCH-10','Méthodologie de recherche, biostatistiques et analyse des données nutritionnelles','enseignement_complementaire','enseignements_complementaires','recherche',NULL,'enseignements.html#methodologie-recherche-biostatistiques-donnees','page_available','draft_in_seed','not_verified',false,jsonb_build_object('slug','methodologie-recherche-biostatistiques-donnees')),
('LEG-NUT-01','Fondements de la nutrition humaine','legacy_page','pages_historiques',NULL,NULL,'module-01.html','page_available','not_integrated','browser_quiz_present',false,jsonb_build_object('candidate_canonical_id','M01','mapping_status','to_review')),
('LEG-NUT-02','Bases de l’alimentation et de la diététique','legacy_page','pages_historiques',NULL,NULL,'module-02.html','page_available','not_integrated','browser_quiz_present',false,jsonb_build_object('candidate_canonical_id',NULL,'mapping_status','to_review')),
('LEG-NUT-03','Sciences des aliments','legacy_page','pages_historiques',NULL,NULL,'module-03.html','page_available','not_integrated','browser_quiz_present',false,jsonb_build_object('candidate_canonical_id',NULL,'mapping_status','to_review')),
('LEG-NUT-04','Toxicologie alimentaire et environnementale','legacy_page','pages_historiques',NULL,NULL,'module-04.html','page_available','not_integrated','browser_quiz_present',false,jsonb_build_object('candidate_canonical_id','M12','mapping_status','to_review')),
('LEG-NUT-05','Épidémiologie nutritionnelle','legacy_page','pages_historiques',NULL,NULL,'module-05.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M25','mapping_status','to_review')),
('LEG-NUT-06','Méthodologie de recherche scientifique','legacy_page','pages_historiques',NULL,NULL,'module-06.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M31','mapping_status','to_review')),
('LEG-NUT-07','Biostatistique appliquée','legacy_page','pages_historiques',NULL,NULL,'module-07.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M32','mapping_status','to_review')),
('LEG-NUT-08','Collecte et gestion des données avec KoboToolbox','legacy_page','pages_historiques',NULL,NULL,'module-08.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M33','mapping_status','to_review')),
('LEG-NUT-09','Analyse des données avec R et Python','legacy_page','pages_historiques',NULL,NULL,'module-09.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M34','mapping_status','to_review')),
('LEG-NUT-10','Rédaction scientifique et Zotero','legacy_page','pages_historiques',NULL,NULL,'module-10.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M36','mapping_status','to_review')),
('LEG-NUT-11','Évaluation de l’état nutritionnel','legacy_page','pages_historiques',NULL,NULL,'module-11.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M19','mapping_status','to_review')),
('LEG-NUT-12','Sécurité alimentaire et nutritionnelle','legacy_page','pages_historiques',NULL,NULL,'module-12.html','page_available','not_integrated','quiz_not_detected',false,jsonb_build_object('candidate_canonical_id','M27','mapping_status','to_review'))
on conflict (content_id) do update set
  title=excluded.title,
  content_type=excluded.content_type,
  track=excluded.track,
  domain=excluded.domain,
  course_code=excluded.course_code,
  source_path=excluded.source_path,
  content_status=excluded.content_status,
  portal_status=excluded.portal_status,
  assessment_status=excluded.assessment_status,
  metadata=excluded.metadata,
  updated_at=now();

commit;

-- Contrôles après exécution
select content_type, track, count(*) as nombre
from public.arsnh_content_registry
group by content_type, track
order by content_type, track;

select count(*) as total_referentiel,
       count(*) filter (where published) as contenus_publies,
       count(*) filter (where content_type='legacy_page') as anciennes_pages_a_revoir
from public.arsnh_content_registry;
