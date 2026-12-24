# Mise en service du portefeuille IA ARSNH — checklist

## Éléments du dépôt
- `supabase/monetisation-ia-v1.sql` : tables, RLS, fonctions RPC.
- `portefeuille-ia.html` : espace apprenant.
- `administration-credits-ia.html` : validation des demandes.
- `cloudflare/assistant-candidature-worker.js` : routes IA et contrôle de session / débit.
- Les pages CV, projets, analyse de données, PowerPoint et entretien ont été modifiées pour demander une session Supabase et transmettre le jeton.

## Variables Cloudflare requises
Dans le Worker `arsnh-candidature-api`, configurer :
- Secret `GEMINI_API_KEY` : clé Gemini.
- Variable `SUPABASE_URL` : `https://srygxdxahdlypgylvkvx.supabase.co`.
- Variable `SUPABASE_ANON_KEY` : clé publishable Supabase.
- Variable `ALLOWED_ORIGIN` : `https://moussboukarysabiou-max.github.io`.

Ne jamais placer une clé `service_role` dans GitHub Pages ou dans le navigateur.

## Ordre de mise en service
1. Exécuter le SQL une seule fois dans le projet Supabase ARSNH.
2. Vérifier les quatre tables `arsnh_ai_packages`, `arsnh_ai_wallets`, `arsnh_ai_topups`, `arsnh_ai_credit_ledger` et les fonctions RPC.
3. Ajouter les variables Supabase et le secret Gemini dans Cloudflare.
4. Déployer le fichier Worker du dépôt dans le Worker réellement utilisé par les pages.
5. Vérifier l'URL du Worker et les journaux Cloudflare.
6. Insérer les forfaits seulement après validation des tarifs et crédits.
7. Tester avec un compte apprenant : connexion, demande de rechargement, validation admin, solde, génération IA, débit et historique.

## Limites à traiter avant encaissement
Le Worker appelle actuellement Gemini, puis tente le débit atomique avant de retourner le résultat. Aucun résultat n'est retourné si le débit échoue, mais une requête Gemini peut avoir été consommée avant le contrôle du solde. Pour éviter cette consommation non payée, implémenter une réservation atomique avant l'appel IA et un remboursement serveur strict en cas d'échec technique confirmé.

Le système n'est pas prêt à encaisser tant que le SQL, les variables Cloudflare, le déploiement du Worker, les forfaits et les tests réels ne sont pas effectués.
