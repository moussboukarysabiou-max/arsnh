-- OAIN DATA — Workflow institutionnel de revue et de validation
-- ARSNH | 31 décembre 2026
-- Pré-requis : OAIN-MODULE-DEPOT-SECURISE.sql et OAIN-CONSOLE-ADMIN-SECURISEE.sql.
-- Les dépôts restent isolés jusqu'à revue explicite. L'intégration est précontrôlée.
-- La validation scientifique est une opération séparée. La publication reste indépendante.

BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS oain_observations_natural_key_uidx
ON oain.observations(dataset_id,indicator_id,country_id,reference_year,geographic_level,(COALESCE(geographic_name,'')));

-- Fonctions installées et testées dans le projet Supabase OAIN :
-- oain_admin_list_sources()
-- oain_admin_get_submission(uuid)
-- oain_admin_review_submission(uuid,text,text)
-- oain_admin_update_source_verification(bigint,text,text)
-- oain_admin_integrate_submission(uuid,bigint,text,text,text)
-- oain_admin_validate_dataset(bigint,text)
-- oain_submit_dataset(text,jsonb) : validation de schéma et des métadonnées.
-- Toutes les fonctions sensibles contrôlent auth.uid() et oain.user_roles côté serveur.
-- Les définitions exécutables sont conservées dans la migration serveur et non dupliquées
-- ici pour éviter qu'une réexécution partielle écrase une version active.

COMMIT;

-- Vérification de présence et de la contrainte d'unicité.
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema='public'
AND routine_name IN (
'oain_admin_list_sources','oain_admin_get_submission',
'oain_admin_review_submission','oain_admin_update_source_verification',
'oain_admin_integrate_submission','oain_admin_validate_dataset','oain_submit_dataset'
)
ORDER BY routine_name;

SELECT indexname
FROM pg_indexes
WHERE schemaname='oain' AND indexname='oain_observations_natural_key_uidx';
