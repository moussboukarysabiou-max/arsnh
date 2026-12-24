# Déploiement de l'API publique OAIN DATA

Cette fonction expose uniquement quatre compteurs agrégés issus du schéma `oain`. Elle ne renvoie aucune ligne individuelle, aucun nom de participant et aucune observation détaillée.

## 1. Déployer la fonction dans Supabase

Dans le projet Supabase ARSNH (URL du projet : `https://srygxdxahdlypgylvkvx.supabase.co`) :

1. Ouvrir **Edge Functions**.
2. Créer une fonction nommée exactement `oain-public-dashboard`.
3. Copier le contenu de `supabase/functions/oain-public-dashboard/index.ts` dans l'éditeur de la fonction et déployer.
4. Dans **Project Settings → Edge Functions → Secrets**, définir `SUPABASE_SERVICE_ROLE_KEY` avec la clé `service_role`. Cette valeur reste exclusivement dans les secrets Supabase. Ne jamais la copier dans GitHub, le HTML ou un message. `SUPABASE_URL` est fourni automatiquement par l’environnement Supabase.
5. Dans **Project Settings → API → Exposed schemas**, ajouter `oain` à la liste des schémas exposés par l’API REST.
6. Redéployer la fonction après avoir défini le secret si Supabase le demande.

La fonction n’expose que des compteurs agrégés. La vérification JWT native est désactivée car le tableau de bord est public. La clé `service_role` n’est utilisée que côté serveur. Les tables restent protégées par RLS et seuls quatre nombres agrégés sont renvoyés.

## 2. Relier le tableau de bord

Le tableau de bord appelle directement l’URL publique de la fonction ; aucune clé n’est à inscrire dans le HTML.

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
