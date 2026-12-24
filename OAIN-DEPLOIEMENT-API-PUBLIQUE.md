# Déploiement final de l'API publique OAIN DATA

Projet Supabase ARSNH : https://srygxdxahdlypgylvkvx.supabase.co

## Fonctionnement

La fonction `oain-public-dashboard` exécute une seule requête SQL agrégée et renvoie quatre compteurs. Elle ne renvoie aucune observation individuelle, aucun nom de participant et aucune valeur nutritionnelle détaillée.

Elle utilise la variable serveur préconfigurée `SUPABASE_DB_URL` et une connexion PostgreSQL directe depuis l'Edge Function. Il n'est donc pas nécessaire d'exposer le schéma `oain` dans la Data API, ni de créer ou copier une clé secrète. La chaîne de connexion reste dans l'environnement Supabase.

## Déploiement dans Supabase

1. Ouvrir le projet ARSNH : https://supabase.com/dashboard/project/srygxdxahdlypgylvkvx
2. Aller dans **Edge Functions**.
3. Créer une fonction nommée exactement `oain-public-dashboard`.
4. Ouvrir le fichier GitHub `supabase/functions/oain-public-dashboard/index.ts` et copier son contenu complet dans l'éditeur.
5. Déployer la fonction.
6. Vérifier que la fonction apparaît avec le statut déployé.

Le fichier `supabase/config.toml` désactive la vérification JWT pour cette fonction publique. L'accès est limité à la méthode GET et à l'origine du site GitHub Pages. La réponse ne contient que des compteurs agrégés.

## URL de l'API

`https://srygxdxahdlypgylvkvx.supabase.co/functions/v1/oain-public-dashboard`

## Test

Ouvrir le tableau de bord : https://moussboukarysabiou-max.github.io/arsnh/oain-dashboard.html

Le bandeau doit afficher **Service de données connecté**. Les compteurs attendus à ce stade, sous réserve de vérifier la base, sont 54 pays référencés, 8 indicateurs documentés, 0 jeu validé et 0 observation validée. Les 54 pays ne signifient pas que les 54 pays disposent de données nutritionnelles.

Si le bandeau indique une erreur, consulter **Edge Functions → oain-public-dashboard → Logs**. Ne jamais publier une chaîne de connexion, un mot de passe PostgreSQL ou une clé secrète.

## Références Supabase

- Connexion PostgreSQL depuis une Edge Function : https://supabase.com/docs/guides/functions/connect-to-postgres
- Variables d'environnement des Edge Functions : https://supabase.com/docs/guides/functions/secrets
