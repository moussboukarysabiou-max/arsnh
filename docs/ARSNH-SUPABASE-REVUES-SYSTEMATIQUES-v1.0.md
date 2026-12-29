# ARSNH — Socle Supabase de gestion des revues systématiques

**Migration :** `supabase/migrations/20261229_arsnh_systematic_reviews_v1.sql`  
**Statut :** script versionné, non déployé ; revue de sécurité et tests requis avant exécution.

## Tables
- `arsnh_review_projects` : projet, question, version de protocole et état.
- `arsnh_review_members` : membres et rôles par projet (owner, reviewer, adjudicator, read_only).
- `arsnh_review_searches` : équations exactes, base, date et nombre de résultats.
- `arsnh_review_records` : références, DOI/PMID, métadonnées et statut.
- `arsnh_review_screenings` : décision individuelle par évaluateur et étape.
- `arsnh_review_adjudications` : décision finale d'arbitrage motivée.
- `arsnh_review_audit` : structure réservée à la traçabilité administrative.

## Contrôles de sécurité
- RLS activé sur toutes les tables.
- Aucun accès anonyme.
- Les évaluateurs ne peuvent enregistrer une décision qu'en leur propre nom.
- L'arbitrage est réservé aux rôles owner/adjudicator.
- Les membres sont gérés par le propriétaire du projet.
- Les décisions sont séparées par évaluateur ; la décision finale n'écrase pas les votes initiaux.

## Points de contrôle avant déploiement
1. Vérifier que la migration de rôles existante est installée et que ses fonctions sont cohérentes avec ce schéma.
2. Tester chaque politique avec au moins un compte owner, deux reviewers, un adjudicator, un utilisateur non membre et anon.
3. Ajouter des triggers d'audit append-only avant production ; la table d'audit est créée mais n'est pas encore alimentée par cette migration.
4. Ajouter des contraintes/triggers empêchant les reviewers de modifier les décisions après verrouillage de l'étape.
5. Tester les conflits de concurrence, la suppression d'un membre et les transitions de statut.
6. Vérifier que l'API n'expose aucune donnée de texte intégral sous licence ou information sensible.
7. Ne pas déployer depuis un navigateur public ; exécuter une migration contrôlée et vérifier les résultats.

## Limitation
Ce socle n'est pas encore une plateforme complète. Il ne fournit pas encore l'interface de connexion, l'import CSV, le dédoublonnage, le calcul PRISMA, la génération d'exports ni l'audit automatique. Il constitue la première couche de données et d'autorisation.
