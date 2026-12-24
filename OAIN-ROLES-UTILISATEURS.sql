-- OAIN DATA — Gestion des rôles applicatifs (socle sécurisé)
-- A exécuter dans Supabase > SQL Editor après OAIN-INSTALLATION-SUPABASE.sql.
-- IMPORTANT : ce script ne donne le rôle admin à personne.
-- L'attribution du premier rôle admin doit être faite manuellement par le propriétaire du projet
-- après vérification de l'identité du compte dans Authentication > Users.

BEGIN;

CREATE TABLE IF NOT EXISTS oain.user_roles (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  app_role text NOT NULL CHECK (
    app_role IN ('admin','scientific_admin','researcher','analyst','contributor','public_reader')
  ),
  is_active boolean NOT NULL DEFAULT true,
  assigned_by uuid REFERENCES auth.users(id),
  assigned_at timestamptz NOT NULL DEFAULT now(),
  notes text
);

ALTER TABLE oain.user_roles ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON oain.user_roles FROM PUBLIC, anon, authenticated;
GRANT SELECT ON oain.user_roles TO authenticated;
GRANT ALL PRIVILEGES ON oain.user_roles TO service_role;

-- Les utilisateurs authentifiés peuvent uniquement lire leur propre rôle.
DROP POLICY IF EXISTS user_roles_read_own ON oain.user_roles;
CREATE POLICY user_roles_read_own
ON oain.user_roles FOR SELECT TO authenticated
USING (user_id = auth.uid());

-- Aucun droit INSERT/UPDATE/DELETE n'est accordé aux utilisateurs depuis le navigateur.
-- Les changements de rôle doivent passer par une procédure d'administration serveur contrôlée.

CREATE INDEX IF NOT EXISTS idx_oain_user_roles_role_active
ON oain.user_roles (app_role, is_active);

COMMIT;

-- Vérification : liste les rôles existants sans révéler de données d'authentification.
SELECT app_role, is_active, count(*) AS utilisateurs
FROM oain.user_roles
GROUP BY app_role, is_active
ORDER BY app_role;

-- Attribution du premier admin :
-- 1) Dans Supabase > Authentication > Users, vérifier le compte personnel du propriétaire.
-- 2) Copier son UUID exact.
-- 3) Exécuter en remplaçant UUID_DU_COMPTE_VERIFIE :
-- INSERT INTO oain.user_roles (user_id, app_role, is_active, notes)
-- VALUES ('UUID_DU_COMPTE_VERIFIE', 'admin', true, 'Premier administrateur OAIN DATA')
-- ON CONFLICT (user_id) DO UPDATE
-- SET app_role = 'admin', is_active = true, assigned_at = now(),
--     notes = 'Administrateur initial vérifié';
