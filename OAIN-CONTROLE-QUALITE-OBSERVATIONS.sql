-- OAIN DATA — Controle qualite des observations
-- ARSNH | Version 1.0 | 24 decembre 2026
-- Pre-requis : schema OAIN, pays, indicateurs et sources deja installes.
-- Ce script cree une vue interne de controle. Il ne valide aucune observation.
-- La vue herite des politiques RLS (security_invoker = true).
-- Aucun acces anonyme n'est accorde.

BEGIN;

CREATE OR REPLACE VIEW oain.v_observation_quality_control
WITH (security_invoker = true)
AS
SELECT
  ob.observation_id,
  ob.dataset_id,
  ds.dataset_code,
  ds.dataset_title,
  ds.dataset_status,
  src.source_name,
  src.verification_status AS source_verification_status,
  ob.indicator_id,
  ind.indicator_code,
  ind.indicator_name,
  dom.domain_code,
  c.iso3,
  c.name_fr AS country_name,
  ob.reference_year,
  ob.geographic_level,
  ob.geographic_name,
  ob.estimate_type,
  ob.value,
  ob.unit,
  ind.unit AS indicator_expected_unit,
  ob.numerator,
  ob.denominator,
  ob.ci_lower,
  ob.ci_upper,
  ob.is_weighted,
  ob.methodology_version,
  ind.methodology_version AS indicator_methodology_version,
  ob.source_reference,
  ob.value_status,
  ob.validation_status,
  ob.validated_at,
  array_remove(ARRAY[
    CASE WHEN ds.dataset_status <> 'validated'
      THEN 'DATASET_NOT_VALIDATED' END,
    CASE WHEN src.verification_status <> 'verified'
      THEN 'SOURCE_NOT_VERIFIED' END,
    CASE WHEN ob.value_status <> 'available'
      THEN 'VALUE_NOT_AVAILABLE' END,
    CASE WHEN ob.value IS NULL
      THEN 'VALUE_MISSING' END,
    CASE WHEN ob.unit IS DISTINCT FROM ind.unit
      THEN 'UNIT_MISMATCH' END,
    CASE WHEN ob.methodology_version IS NULL
           OR ob.methodology_version IS DISTINCT FROM ind.methodology_version
      THEN 'METHODOLOGY_VERSION_MISMATCH' END,
    CASE WHEN ob.source_reference IS NULL OR btrim(ob.source_reference) = ''
      THEN 'SOURCE_REFERENCE_MISSING' END,
    CASE WHEN ob.reference_year < 1900 OR ob.reference_year > 2200
      THEN 'REFERENCE_YEAR_OUT_OF_RANGE' END,
    CASE WHEN ob.denominator IS NOT NULL AND ob.denominator <= 0
      THEN 'DENOMINATOR_NOT_POSITIVE' END,
    CASE WHEN ob.numerator IS NOT NULL AND ob.denominator IS NOT NULL
              AND ob.numerator > ob.denominator
      THEN 'NUMERATOR_EXCEEDS_DENOMINATOR' END,
    CASE WHEN ob.ci_lower IS NOT NULL AND ob.ci_upper IS NOT NULL
              AND ob.ci_lower > ob.ci_upper
      THEN 'CONFIDENCE_INTERVAL_INVALID' END,
    CASE WHEN NOT EXISTS (
      SELECT 1
      FROM oain.dataset_countries dc
      WHERE dc.dataset_id = ob.dataset_id
        AND dc.country_id = ob.country_id
    ) THEN 'COUNTRY_NOT_LINKED_TO_DATASET' END,
    CASE WHEN ob.validation_status = 'validated'
              AND ob.validated_at IS NULL
      THEN 'VALIDATION_TIMESTAMP_MISSING' END
  ]::text[], NULL) AS quality_alerts,
  CASE
    WHEN ob.validation_status = 'validated'
      AND ds.dataset_status = 'validated'
      AND src.verification_status = 'verified'
      AND ob.value_status = 'available'
      AND ob.value IS NOT NULL
      AND ob.unit = ind.unit
      AND ob.methodology_version = ind.methodology_version
      AND ob.source_reference IS NOT NULL
      AND btrim(ob.source_reference) <> ''
      AND ob.denominator IS DISTINCT FROM 0
      AND (ob.numerator IS NULL OR ob.denominator IS NULL OR ob.numerator <= ob.denominator)
      AND (ob.ci_lower IS NULL OR ob.ci_upper IS NULL OR ob.ci_lower <= ob.ci_upper)
      AND EXISTS (
        SELECT 1
        FROM oain.dataset_countries dc
        WHERE dc.dataset_id = ob.dataset_id
          AND dc.country_id = ob.country_id
      )
      AND ob.validated_at IS NOT NULL
    THEN 'ELIGIBLE_FOR_SCIENTIFIC_REVIEW'
    ELSE 'NOT_READY'
  END AS quality_result
FROM oain.observations ob
JOIN oain.datasets ds ON ds.dataset_id = ob.dataset_id
JOIN oain.data_sources src ON src.source_id = ds.source_id
JOIN oain.indicators ind ON ind.indicator_id = ob.indicator_id
JOIN oain.indicator_domains dom ON dom.domain_id = ind.domain_id
JOIN oain.countries c ON c.country_id = ob.country_id;

-- Acces minimal : aucune lecture pour anon/authenticated.
REVOKE ALL ON oain.v_observation_quality_control FROM PUBLIC, anon, authenticated;
GRANT SELECT ON oain.v_observation_quality_control TO service_role;

COMMIT;

-- Controle technique : verifier l'existence de la vue.
SELECT table_schema, table_name
FROM information_schema.views
WHERE table_schema = 'oain'
  AND table_name = 'v_observation_quality_control';

-- Controle du nombre d'observations et de celles pretes pour revue.
SELECT
  COUNT(*) AS observations_total,
  COUNT(*) FILTER (WHERE quality_result = 'ELIGIBLE_FOR_SCIENTIFIC_REVIEW') AS pretes_pour_revue,
  COUNT(*) FILTER (WHERE quality_result = 'NOT_READY') AS non_pretes
FROM oain.v_observation_quality_control;

-- La vue peut etre vide : cela signifie simplement qu'aucune observation
-- n'a encore ete importee. Aucun chiffre n'est cree par ce script.
