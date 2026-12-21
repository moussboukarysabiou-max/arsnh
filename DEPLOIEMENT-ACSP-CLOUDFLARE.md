# Déploiement du backend ACSP ARSNH

## Ce qui est inclus
- Recherche réelle dans Europe PMC, PubMed, Crossref et OpenAlex.
- Transmission au modèle Gemini 2.5 Flash d'un dossier documentaire constitué des notices retournées.
- Citations [S1], [S2]... limitées aux références effectivement récupérées par le Worker.
- Réponse JSON compatible avec la page `acsp.html`.
- Contrôle strict de l'origine GitHub Pages et de la route `/api/assist`.
- Clé Gemini conservée côté serveur, jamais dans le navigateur.

## Prérequis
Un compte Cloudflare avec accès au Worker existant `arsnh-acsp-api`, et une clé API Gemini active. Ne jamais mettre cette clé dans GitHub ni dans un fichier public.

## Déploiement depuis le tableau de bord Cloudflare
1. Ouvrir Workers & Pages puis le Worker `arsnh-acsp-api`.
2. Ouvrir Edit code et remplacer le code du Worker par le contenu de `workers/acsp-worker.js`.
3. Dans Settings > Variables and Secrets, créer le secret `GEMINI_API_KEY` avec la clé Gemini.
4. Définir la variable `ALLOWED_ORIGIN` à `https://moussboukarysabiou-max.github.io`.
5. Enregistrer et déployer.
6. Vérifier que le Worker conserve son adresse : `https://arsnh-acsp-api.moussboukarysabiou.workers.dev`.

## Test après déploiement
Depuis la page publique `https://moussboukarysabiou-max.github.io/arsnh/acsp.html`, soumettre une question précise, par exemple : « Quelle différence biochimique existe entre amidon et fibres alimentaires ? ». Vérifier :
- réponse directe en français ;
- sources réelles retournées avec titre et URL ;
- citations [S1] qui correspondent aux références listées ;
- absence de DOI ou de chiffres inventés ;
- message honnête si les bases ne retournent aucune source.

## Limites connues
- L'interrogation d'une base ne constitue pas une revue systématique.
- Les résumés ne remplacent pas les textes intégraux.
- Les bases peuvent être indisponibles, incomplètes ou retourner des résultats peu pertinents.
- Le Worker ne contourne aucun paywall et ne pose pas de diagnostic médical.
- La limitation de débit et un mécanisme anti-abus doivent être ajoutés avant une ouverture à grande échelle.
