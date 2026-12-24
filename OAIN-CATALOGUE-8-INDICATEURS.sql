-- OAIN DATA — Catalogue initial de 8 indicateurs nutritionnels
-- ARSNH | Version 1.0 | 24 decembre 2026
-- Pre-requis : OAIN-INSTALLATION-SUPABASE.sql et OAIN-REFERENTIEL-54-PAYS.sql
-- Ce script documente des indicateurs. Il n'ajoute aucune observation ni valeur statistique.
-- Les definitions doivent etre conservees avec leur version methodologique lors des analyses.

BEGIN;

INSERT INTO oain.indicators
  (domain_id, indicator_code, indicator_name, definition, unit, reference_standard, methodology_version)
SELECT d.domain_id, v.indicator_code, v.indicator_name, v.definition, v.unit, v.reference_standard, v.methodology_version
FROM (VALUES
  (
    'IYCF',
    'MDD_CHILD_6_23M',
    'Diversite alimentaire minimale des enfants de 6 a 23 mois',
    'Proportion des enfants ages de 6 a 23 mois ayant consomme des aliments appartenant a au moins 5 des 8 groupes alimentaires definis par l indicateur OMS/UNICEF. Mesure fondee sur le rappel de la veille et de la nuit precedentes.',
    'Pourcentage',
    'WHO and UNICEF (2021), Indicators for assessing infant and young child feeding practices: definitions and measurement methods.',
    'WHO-UNICEF-IYCF-2021'
  ),
  (
    'IYCF',
    'MAD_CHILD_6_23M',
    'Regime alimentaire minimum acceptable des enfants de 6 a 23 mois',
    'Proportion des enfants ages de 6 a 23 mois qui satisfont simultanement aux criteres de diversite alimentaire minimale et de frequence minimale des repas, avec les adaptations prevues par la methode OMS/UNICEF selon le statut d allaitement.',
    'Pourcentage',
    'WHO and UNICEF (2021), Indicators for assessing infant and young child feeding practices: definitions and measurement methods.',
    'WHO-UNICEF-IYCF-2021'
  ),
  (
    'IYCF',
    'MMF_CHILD_6_23M',
    'Frequence minimale des repas des enfants de 6 a 23 mois',
    'Proportion des enfants ages de 6 a 23 mois atteignant le nombre minimal de repas solides, semi-solides ou mous au cours de la veille et de la nuit precedentes. Les seuils varient selon l age et le statut d allaitement, conformement au guide OMS/UNICEF.',
    'Pourcentage',
    'WHO and UNICEF (2021), Indicators for assessing infant and young child feeding practices: definitions and measurement methods.',
    'WHO-UNICEF-IYCF-2021'
  ),
  (
    'WOMEN',
    'MDD_W_15_49',
    'Diversite alimentaire minimale des femmes de 15 a 49 ans',
    'Proportion des femmes agees de 15 a 49 ans ayant consomme au moins 5 des 10 groupes alimentaires definis par la methode MDD-W au cours des 24 heures precedentes. La grossesse et les autres criteres d eligibilite doivent etre documentes.',
    'Pourcentage',
    'FAO (2016), Minimum Dietary Diversity for Women: A Guide to Measurement.',
    'FAO-MDDW-2016'
  ),
  (
    'ANTHRO',
    'STUNTING_U5',
    'Prevalence du retard de croissance chez les enfants de moins de 5 ans',
    'Proportion des enfants de 0 a 59 mois dont le rapport taille-pour-age ou longueur-pour-age est inferieur a -2 ecarts-types de la mediane des normes OMS de croissance de l enfant.',
    'Pourcentage',
    'WHO Child Growth Standards (2006); WHO and UNICEF Joint Child Malnutrition Estimates methodology.',
    'WHO-CGS-2006'
  ),
  (
    'ANTHRO',
    'WASTING_U5',
    'Prevalence de l emaciation chez les enfants de moins de 5 ans',
    'Proportion des enfants de 0 a 59 mois dont le rapport poids-pour-taille ou poids-pour-longueur est inferieur a -2 ecarts-types de la mediane des normes OMS de croissance de l enfant.',
    'Pourcentage',
    'WHO Child Growth Standards (2006); WHO and UNICEF Joint Child Malnutrition Estimates methodology.',
    'WHO-CGS-2006'
  ),
  (
    'ANTHRO',
    'UNDERWEIGHT_U5',
    'Prevalence de l insuffisance ponderale chez les enfants de moins de 5 ans',
    'Proportion des enfants de 0 a 59 mois dont le rapport poids-pour-age est inferieur a -2 ecarts-types de la mediane des normes OMS de croissance de l enfant.',
    'Pourcentage',
    'WHO Child Growth Standards (2006); WHO and UNICEF Joint Child Malnutrition Estimates methodology.',
    'WHO-CGS-2006'
  ),
  (
    'FOODSEC',
    'FIES_MOD_SEV',
    'Prevalence de l insecurite alimentaire moderee ou grave',
    'Proportion de la population vivant dans des menages dont le niveau d experience de l insecurite alimentaire est classe modere ou grave selon l echelle FIES, apres application de la methode de mesure et de calibrage FAO.',
    'Pourcentage',
    'FAO Voices of the Hungry; Food Insecurity Experience Scale (FIES): survey modules and methodology.',
    'FAO-FIES-METHODOLOGY'
  )
) AS v(domain_code, indicator_code, indicator_name, definition, unit, reference_standard, methodology_version)
JOIN oain.indicator_domains d ON d.domain_code = v.domain_code
ON CONFLICT (indicator_code) DO UPDATE
SET domain_id = EXCLUDED.domain_id,
    indicator_name = EXCLUDED.indicator_name,
    definition = EXCLUDED.definition,
    unit = EXCLUDED.unit,
    reference_standard = EXCLUDED.reference_standard,
    methodology_version = EXCLUDED.methodology_version,
    is_active = true;

COMMIT;

-- Controle 1 : huit indicateurs attendus.
SELECT COUNT(*) AS total_indicateurs
FROM oain.indicators
WHERE is_active = true;

-- Controle 2 : repartition par domaine.
SELECT d.domain_code, d.domain_name, COUNT(i.indicator_id) AS nombre_indicateurs
FROM oain.indicator_domains d
LEFT JOIN oain.indicators i ON i.domain_id = d.domain_id AND i.is_active = true
GROUP BY d.domain_id, d.domain_code, d.domain_name
ORDER BY d.domain_code;

-- Controle 3 : catalogue documente.
SELECT i.indicator_code, i.indicator_name, d.domain_code,
       i.unit, i.methodology_version, i.reference_standard
FROM oain.indicators i
JOIN oain.indicator_domains d ON d.domain_id = i.domain_id
ORDER BY d.domain_code, i.indicator_code;
