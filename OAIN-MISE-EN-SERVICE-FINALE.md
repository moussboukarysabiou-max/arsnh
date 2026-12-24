# OAIN DATA — Mise en service et ouverture contrôlée

Version 1.0 — ARSNH

## État publié

Les pages suivantes sont publiées sur GitHub Pages :
- Tableau de bord connecté à Supabase : https://moussboukarysabiou-max.github.io/arsnh/oain-dashboard.html
- Répertoire interactif des 54 pays : https://moussboukarysabiou-max.github.io/arsnh/oain-repertoire-pays.html
- Catalogue scientifique des 8 indicateurs : https://moussboukarysabiou-max.github.io/arsnh/oain-catalogue-indicateurs.html
- Répertoire documentaire de 12 sources : https://moussboukarysabiou-max.github.io/arsnh/oain-sources-documentaires.html
- Précontrôle CSV local : https://moussboukarysabiou-max.github.io/arsnh/oain-precontrole-import.html

Le tableau de bord public interroge l'Edge Function `oain-public-dashboard`. Les compteurs du référentiel sont distincts des estimations nutritionnelles. Le nombre d'observations validées est actuellement nul tant qu'aucune donnée réelle n'a été importée et approuvée.

## Sécurité et limites actuelles

- Le schéma `oain` est protégé par RLS.
- Les tables d'importation sont réservées au rôle serveur `service_role`.
- Aucune clé `service_role`, clé secrète ou mot de passe ne doit être placé dans le code HTML public ou dans GitHub.
- Le précontrôle CSV s'exécute dans le navigateur et n'envoie aucun fichier à Supabase.
- Le dépôt central, la revue scientifique et la publication des observations ne sont pas encore exposés comme fonctions publiques. Ne pas ouvrir une écriture anonyme sur les tables.
- Les 12 sources sont enregistrées mais encore marquées `not_verified`. Leur présence ne prouve pas qu'un jeu de données a été téléchargé ou contrôlé.

## Dernière opération SQL requise pour les rôles

Dans Supabase > SQL Editor, exécuter le fichier `OAIN-ROLES-UTILISATEURS.sql`.

Puis, dans Authentication > Users, retrouver le compte du propriétaire et copier son UUID. Après vérification de l'identité, exécuter la requête d'attribution admin commentée à la fin du fichier en remplaçant le marqueur par cet UUID exact.

Ne jamais attribuer le rôle admin à un UUID non vérifié. Ce script ne crée pas automatiquement un administrateur.

## Contrôles avant ouverture aux chercheurs

1. Confirmer que l'Edge Function publique renvoie HTTP 200 sans clé privée et que CORS autorise uniquement l'origine GitHub Pages attendue.
2. Vérifier que `verify_jwt = false` est configuré uniquement pour la fonction de lecture publique. Toute fonction d'écriture doit exiger une session authentifiée et vérifier le rôle côté serveur.
3. Tester chaque rôle avec des comptes distincts : admin, scientific_admin, researcher, analyst, contributor, public_reader.
4. Implémenter une fonction serveur d'importation qui vérifie le rôle, la taille/type du fichier, les champs autorisés et les limites de lignes, puis écrit uniquement dans la zone tampon.
5. Faire contrôler les lignes par l'équipe scientifique avant leur intégration dans `observations`.
6. Ne publier que des données agrégées dont la licence et l'autorisation de diffusion sont documentées.

## Décision de lancement

À ce stade, OAIN DATA peut être présenté comme un portail institutionnel public de consultation du référentiel, de documentation méthodologique et de précontrôle local des fichiers. Il ne doit pas encore être présenté comme un observatoire alimenté en estimations nutritionnelles validées ni comme une plateforme ouverte de dépôt de données.

La mise en service complète de l'espace privé dépend encore des opérations Supabase décrites ci-dessus et de tests d'autorisation réels.
