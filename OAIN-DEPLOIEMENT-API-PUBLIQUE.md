# Déploiement de l'API publique OAIN DATA

Cette fonction expose uniquement quatre compteurs agrégés issus du schéma `oain`. Elle ne renvoie aucune ligne individuelle, aucun nom de participant et aucune observation détaillée.

## 1. Déployer la fonction dans Supabase

Dans le projet Supabase ARSNH (URL du projet : `https://srygxdxahdlypgylvkvx.supabase.co`) :

1. Ouvrir **Edge Functions**.
2. Créer une fonction nommée exactement `oain-public-dashboard`.
3. Copier le contenu de `supabase/functions/oain-public-dashboard/index.ts` dans l'éditeur de la fonction et déployer.
4. Dans **Project Settings → Edge Functions → Secrets** (ou les secrets de la fonction), définir :
   - `SUPABASE_URL` = URL du projet Supabase.
   - `SUPABASE_SERVICE_ROLE_KEY` = clé `service_role` du projet. Cette valeur reste exclusivement dans les secrets Supabase. Ne jamais la copier dans GitHub, le HTML ou un message.
   - `SUPABASE_ANON_KEY` = clé publique `anon` / publishable du projet.
5. Redéployer la fonction après avoir défini les secrets si Supabase le demande.

La fonction vérifie l'origine GitHub Pages et l'en-tête `apikey`. La vérification JWT native est désactivée pour permettre l'appel public contrôlé ; la clé publique reste non secrète. La clé `service_role` n'est utilisée que côté serveur.

## 2. Relier le tableau de bord

Dans `oain-dashboard.html`, remplacer la valeur de `SUPABASE_ANON_KEY` par la clé publique `anon` / publishable du projet, puis publier le fichier GitHub Pages. Ne jamais utiliser la clé `service_role`.

L'URL appelée est :
`https://srygxdxahdlypgylvkvx.supabase.co/functions/v1/oain-public-dashboard`

## 3. Règles de publication

- Pays référencés = pays actifs du référentiel, pas pays couverts par des données.
- Indicateurs documentés = indicateurs actifs du catalogue, pas indicateurs ayant des résultats.
- Jeux de données validés = jeux au statut `validated`.
- Observations validées = observations au statut `validated` et avec `value_status='available'`.
- Zéro observation validée signifie qu'aucun résultat statistique n'est actuellement publiable ; ce n'est pas une valeur nutritionnelle égale à zéro.

## 4. Test

Ouvrir le tableau de bord public et vérifier que le bandeau devient « Service de données connecté ». En cas d'erreur, consulter Edge Functions → Logs. Ne jamais publier une clé secrète dans un dépôt public.
