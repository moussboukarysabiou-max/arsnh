# ARSNH — Correctifs de sécurité du gestionnaire de revues

**Migration :** `supabase/migrations/20261229_arsnh_systematic_reviews_security_v2.sql`  
**Dépendance :** migration initiale `20261229_arsnh_systematic_reviews_v1.sql`.  
**Statut :** code versionné ; non exécuté dans Supabase et non validé par tests d'intégration.

## Corrections apportées
1. Création automatique de l'appartenance `owner` lors de la création d'un projet.
2. Confidentialité des décisions : un reviewer ne voit que ses propres décisions ; owner/adjudicator peuvent voir les décisions pour la supervision et l'arbitrage.
3. Vérification serveur de la cohérence entre `record_id` et `project_id`.
4. Mise à jour automatique de `updated_at`.
5. Triggers d'audit sur insertions, modifications et suppressions des tables principales.

## Vérifications indispensables avant production
- Exécuter les deux migrations dans l'ordre dans un environnement de test.
- Tester le propriétaire, deux évaluateurs, un arbitre, un non-membre et le rôle anon.
- Vérifier que deux reviewers ne peuvent pas lire les décisions l'un de l'autre, même par requête REST directe.
- Vérifier qu'un utilisateur ne peut pas injecter un `project_id` appartenant à un autre projet.
- Vérifier que les événements d'audit sont écrits et que les clients ne peuvent pas modifier/supprimer les lignes d'audit.
- Vérifier les droits sur `arsnh_review_members` : la politique owner doit empêcher toute auto-attribution de rôle par un membre ordinaire.
- Contrôler les contenus du journal : ne pas y conserver de texte intégral sous licence, données personnelles ou secrets.
- Tester les suppressions en cascade et la conservation réglementaire des traces.

## Réserve de sécurité
Le trigger d'audit capture les valeurs de lignes dans `details`. Avant la production, réduire ou pseudonymiser les champs journalisés si les tables contiennent des abstracts, URI privés ou données personnelles. La politique de rétention du journal doit être définie.
