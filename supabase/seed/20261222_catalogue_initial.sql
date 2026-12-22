-- ARSNH : initialisation du catalogue pédagogique (6 formations / 36 modules)
-- Les formations restent non publiées après insertion.
begin;

with inserted_courses as (
  insert into public.arsnh_courses (course_code,title,description,department_id,passing_score,required_modules,published)
  values
('ARSNH-A','Fondements scientifiques de la nutrition humaine','Concepts fondamentaux, biochimie métabolique, physiologie digestive, bioénergétique, micronutriments et références nutritionnelles.',NULL,70,6,false),
('ARSNH-B','Sciences des aliments, technologie et sécurité sanitaire','Composition chimique, chimie et transformation des aliments, hygiène, microbiologie, conservation et toxicologie alimentaire.',NULL,70,6,false),
('ARSNH-C','Nutrition au cours du cycle de vie','Nutrition préconceptionnelle, grossesse, allaitement, nourrisson, enfant, adolescent, adulte, personne âgée et sport.',NULL,70,6,false),
('ARSNH-D','Nutrition clinique et diététique','Évaluation nutritionnelle, diététique, prise en charge clinique, maladies métaboliques et cardiovasculaires, pathologies et soins.',NULL,70,6,false),
('ARSNH-E','Nutrition de santé publique et sécurité alimentaire','Épidémiologie nutritionnelle, malnutrition, systèmes alimentaires, surveillance, politiques et changement de comportement.',NULL,70,6,false),
('ARSNH-F','Méthodologie scientifique, biostatistique et sciences des données','Recherche, biostatistique, échantillonnage, enquêtes, gestion des données, outils numériques et intégrité scientifique.',NULL,70,6,false)
  on conflict (course_code) do update set title=excluded.title, description=excluded.description, required_modules=excluded.required_modules
  returning id, course_code
), all_courses as (
  select id, course_code from public.arsnh_courses where course_code in ('ARSNH-A','ARSNH-B','ARSNH-C','ARSNH-D','ARSNH-E','ARSNH-F')
)
insert into public.arsnh_course_modules (course_id,module_code,title,sequence_no,published,estimated_minutes)
select c.id, v.module_code, v.title, v.sequence_no, false, 90
from all_courses c
join (values
('ARSNH-A','M01','Fondements scientifiques de la nutrition humaine',1),
('ARSNH-A','M02','Biochimie nutritionnelle et métabolisme',2),
('ARSNH-A','M03','Physiologie de la digestion et de l’absorption intestinale',3),
('ARSNH-A','M04','Métabolisme énergétique et régulation hormonale',4),
('ARSNH-A','M05','Micronutriments : vitamines, minéraux et oligoéléments',5),
('ARSNH-A','M06','Besoins nutritionnels et références nutritionnelles',6),
('ARSNH-B','M07','Composition chimique et valeur nutritionnelle des aliments',7),
('ARSNH-B','M08','Chimie et biochimie des aliments',8),
('ARSNH-B','M09','Technologie et transformation des aliments',9),
('ARSNH-B','M10','Hygiène alimentaire et sécurité sanitaire des aliments',10),
('ARSNH-B','M11','Microbiologie alimentaire et conservation',11),
('ARSNH-B','M12','Toxicologie alimentaire et environnementale',12),
('ARSNH-C','M13','Nutrition préconceptionnelle et nutrition maternelle',13),
('ARSNH-C','M14','Nutrition pendant la grossesse et l’allaitement',14),
('ARSNH-C','M15','Nutrition du nourrisson et alimentation du jeune enfant',15),
('ARSNH-C','M16','Nutrition de l’enfant et de l’adolescent',16),
('ARSNH-C','M17','Nutrition de l’adulte et de la personne âgée',17),
('ARSNH-C','M18','Nutrition, activité physique et sport',18),
('ARSNH-D','M19','Évaluation de l’état nutritionnel',19),
('ARSNH-D','M20','Diététique générale et planification alimentaire',20),
('ARSNH-D','M21','Nutrition clinique et prise en charge diététique',21),
('ARSNH-D','M22','Nutrition et maladies métaboliques et cardiovasculaires',22),
('ARSNH-D','M23','Nutrition et pathologies digestives, rénales et hépatiques',23),
('ARSNH-D','M24','Nutrition hospitalière, dénutrition et soins nutritionnels',24),
('ARSNH-E','M25','Épidémiologie nutritionnelle',25),
('ARSNH-E','M26','Malnutrition : dénutrition, carences et surcharge pondérale',26),
('ARSNH-E','M27','Sécurité alimentaire, systèmes alimentaires et nutrition',27),
('ARSNH-E','M28','Surveillance nutritionnelle et systèmes d’information',28),
('ARSNH-E','M29','Programmes, politiques et interventions en nutrition',29),
('ARSNH-E','M30','Promotion de la santé, éducation nutritionnelle et changement de comportement',30),
('ARSNH-F','M31','Méthodologie de recherche scientifique',31),
('ARSNH-F','M32','Biostatistique appliquée à la nutrition',32),
('ARSNH-F','M33','Échantillonnage, enquêtes et méthodes de collecte des données',33),
('ARSNH-F','M34','Gestion, nettoyage et analyse des données nutritionnelles',34),
('ARSNH-F','M35','Outils numériques : KoboToolbox, Excel, R, Python et bases de données',35),
('ARSNH-F','M36','Rédaction scientifique, Zotero, publication et intégrité scientifique',36)
) as v(course_code,module_code,title,sequence_no) on v.course_code=c.course_code
where not exists (select 1 from public.arsnh_course_modules x where x.course_id=c.id and x.module_code=v.module_code);

commit;

-- Contrôle après exécution :
select (select count(*) from public.arsnh_courses where course_code like 'ARSNH-%') as formations,
       (select count(*) from public.arsnh_course_modules m join public.arsnh_courses c on c.id=m.course_id where c.course_code like 'ARSNH-%') as modules;
