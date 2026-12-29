# ARSNH — Correctifs de sécurité v2 pour les revues

Cette migration doit être exécutée après la migration v1.

## Corrections apportées
1. À la création d'un projet, le créateur reçoit automatiquement le rôle `owner`. Cela corrige le blocage de la première version où la politique RLS de gestion des membres exigeait déjà le rôle owner pour pouvoir s'ajouter lui-même.
2. Les décisions de sélection sont append-only côté évaluateurs : les droits UPDATE/DELETE sont retirés et la politique de mise à jour supprimée.
3. Les insertions, modifications et suppressions de références, changements de membres et arbitrages sont journalisés par trigger dans `arsnh_review_audit`.

## Contrôles indispensables
- Vérifier que les triggers compilent sur le projet Supabase cible.
- Tester l'identité `auth.uid()` dans les triggers.
- Vérifier que les journaux n'exposent pas de résumés ou contenus sous licence à des utilisateurs non autorisés.
- Tester les droits des rôles owner, reviewer, adjudicator et read_only, ainsi qu'un compte non membre et anon.
- Tester la suppression d'un membre, les changements de rôle et les conflits concurrents.

La migration ne crée aucun compte utilisateur et ne désigne aucun administrateur à l'avance. Le créateur d'un projet devient owner de ce projet uniquement.
