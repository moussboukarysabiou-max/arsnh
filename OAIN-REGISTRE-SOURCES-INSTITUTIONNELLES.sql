-- OAIN DATA — Registre initial des sources institutionnelles
-- ARSNH | Version 1.0 | 24 decembre 2026
-- A executer apres l'installation du schema OAIN.
-- Les sources sont enregistrees comme NON VERIFIEES.
-- L'inscription d'une source ne signifie pas que ses donnees ont ete importees
-- ni que toutes ses publications sont utilisables pour chaque indicateur.
-- Verifier chaque URL, publication, licence, population, methode et periode
-- avant validation scientifique d'un jeu de donnees.

BEGIN;

INSERT INTO oain.organizations (name, acronym, organization_type, website_url)
SELECT v.name, v.acronym, v.organization_type, v.website_url
FROM (VALUES
  ('Organisation mondiale de la Sante','OMS','organisation_internationale','https://www.who.int/'),
  ('Fonds des Nations Unies pour l enfance','UNICEF','organisation_internationale','https://www.unicef.org/'),
  ('Organisation des Nations Unies pour l alimentation et l agriculture','FAO','organisation_internationale','https://www.fao.org/'),
  ('Programme alimentaire mondial','PAM','organisation_internationale','https://www.wfp.org/'),
  ('Banque mondiale','WORLD_BANK','institution_financiere_internationale','https://www.worldbank.org/'),
  ('The DHS Program','DHS','programme_enquetes','https://dhsprogram.com/'),
  ('Multiple Indicator Cluster Surveys','MICS','programme_enquetes','https://mics.unicef.org/'),
  ('Integrated Food Security Phase Classification','IPC','initiative_interinstitutionnelle','https://www.ipcinfo.org/'),
  ('Organisation mondiale de la Sante - Bureau regional Afrique','WHO_AFRO','organisation_regionale','https://www.afro.who.int/'),
  ('Organisation Ouest Africaine de la Sante','OOAS','organisation_regionale','https://www.wahooas.org/')
) AS v(name, acronym, organization_type, website_url)
WHERE NOT EXISTS (
  SELECT 1 FROM oain.organizations o
  WHERE lower(o.name) = lower(v.name)
);

INSERT INTO oain.data_sources
  (organization_id, source_name, source_type, official_url, verification_status, notes)
SELECT o.organization_id, v.source_name, 'institutional', v.official_url,
       'not_verified', v.notes
FROM (VALUES
  ('Organisation mondiale de la Sante','WHO Global Health Observatory','https://www.who.int/data/gho','Portail de donnees sanitaires OMS; verifier la serie, la definition et la date de mise a jour.'),
  ('Organisation mondiale de la Sante','WHO nutrition data','https://www.who.int/health-topics/nutrition','Portail thematique nutrition OMS; identifier la publication ou base precise avant import.'),
  ('Fonds des Nations Unies pour l enfance','UNICEF Data','https://data.unicef.org/','Portail de statistiques UNICEF; verifier les metadonnees et la source primaire de chaque estimation.'),
  ('Fonds des Nations Unies pour l enfance','UNICEF MICS','https://mics.unicef.org/','Programme d enquetes menages; verifier rapports, microdonnees, pays et cycles.'),
  ('Organisation des Nations Unies pour l alimentation et l agriculture','FAOSTAT','https://www.fao.org/faostat/','Base statistique FAO; verifier domaine, unite, couverture et methode.'),
  ('Organisation des Nations Unies pour l alimentation et l agriculture','FAO Food Insecurity Experience Scale','https://www.fao.org/in-action/voices-of-the-hungry/','Documentation FIES; verifier methode de calibration et niveau de representation.'),
  ('Programme alimentaire mondial','WFP publications and data','https://www.wfp.org/publications','Rapports et analyses PAM; chaque document doit etre identifie et date.'),
  ('Banque mondiale','World Bank Data','https://data.worldbank.org/','Indicateurs de developpement; verifier indicateur, producteur initial et metadata.'),
  ('The DHS Program','DHS surveys and datasets','https://dhsprogram.com/data/','Enquetes demographiques et de sante; verifier acces, cycle, questionnaire et plan d analyse.'),
  ('Integrated Food Security Phase Classification','IPC analyses','https://www.ipcinfo.org/','Analyses de securite alimentaire et nutrition; conserver phase, periode, zone et rapport source.'),
  ('Organisation mondiale de la Sante - Bureau regional Afrique','WHO AFRO data and publications','https://www.afro.who.int/','Publications et donnees regionales OMS Afrique; verifier la serie et le producteur.'),
  ('Organisation Ouest Africaine de la Sante','OOAS publications and data','https://www.wahooas.org/','Source regionale ouest-africaine; verifier la publication, le perimetre et la methode.')
) AS v(organization_name, source_name, official_url, notes)
JOIN oain.organizations o ON o.name = v.organization_name
WHERE NOT EXISTS (
  SELECT 1 FROM oain.data_sources s
  WHERE lower(s.source_name) = lower(v.source_name)
);

COMMIT;

-- Controle : 10 organisations et 12 sources sont attendues si la base etait vide.
SELECT COUNT(*) AS organisations_repertoriees
FROM oain.organizations;

SELECT verification_status, COUNT(*) AS nombre_sources
FROM oain.data_sources
GROUP BY verification_status
ORDER BY verification_status;

SELECT o.acronym, s.source_name, s.official_url, s.verification_status
FROM oain.data_sources s
LEFT JOIN oain.organizations o ON o.organization_id = s.organization_id
ORDER BY o.acronym, s.source_name;
