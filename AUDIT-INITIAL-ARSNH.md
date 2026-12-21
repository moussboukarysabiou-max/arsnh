# ARSNH — Audit technique initial
Date de l'inspection : 21 décembre 2026
Dépôt : https://github.com/moussboukarysabiou-max/arsnh
Branche inspectée : `main`

## Portée et méthode
Inspection en lecture du dépôt GitHub connecté : métadonnées du dépôt, inventaire de la racine et lecture de fichiers stratégiques. Cet audit ne constitue pas encore un test navigateur, un audit de sécurité complet, ni une validation fonctionnelle de chaque page ou des politiques Supabase.

## État constaté
- Dépôt accessible : oui.
- Branche par défaut : `main`.
- Permissions accordées à la connexion : lecture et écriture.
- Visibilité du dépôt : publique.
- Éléments à la racine : 78 entrées au moment de l'inspection.
- Pages/fonctionnalités repérées : accueil, formations, recherche scientifique, ressources, outils, répertoire panafricain, centre de veille, gestion des attestations et fichiers de données.

## Fichiers examinés
- `index.html` : page d'accueil et interface d'installation PWA.
- `manifest.json` : manifeste PWA avec portée `/arsnh/`.
- `service-worker.js` : cache applicatif et stratégie réseau prioritaire.
- `README.md` : documentation du projet.
- `formations.html` : présentation du parcours de formation.
- `recherche-scientifique.html` et `search.js` : recherche documentaire.
- `plateforme-attestations.html` : interface de gestion connectée à Supabase.
- `site.js` : script de navigation partagé.

## Constats vérifiés
1. Le README décrit encore un « site institutionnel V1 (prototype statique) » et indique que le projet ne comprend pas de comptes utilisateurs ni de base de données. Cette description ne reflète plus entièrement le dépôt actuel : la page `plateforme-attestations.html` contient une intégration Supabase Auth et des appels applicatifs à la base. Le README doit donc être actualisé après inventaire fonctionnel.
2. La page d'accueil et le manifeste utilisent les chemins GitHub Pages sous `/arsnh/`.
3. Le service worker porte le cache `arsnh-static-v3`, supprime certains anciens caches ARSNH, et adopte une stratégie réseau prioritaire avec recours au cache en cas d'échec réseau. À l'installation, seuls la racine de l'application et le manifeste sont explicitement pré-cachés ; les ressources visitées peuvent ensuite être mises en cache à la demande.
4. La page de formations annonce six domaines et 36 modules et précise que les niveaux Master et Doctorat sont des niveaux pédagogiques internes, sans prétention de reconnaissance étatique ni d'équivalence universitaire.
5. La page de recherche scientifique contient une interface de recherche documentaire et un code client distinct. Le README mentionne Europe PMC, PubMed/NCBI E-utilities et OpenAlex ; les résultats doivent rester vérifiés dans les bases sources.
6. La page d'attestations utilise une clé Supabase de type publishable dans le navigateur. Ce type de clé est destiné à l'accès client ; la sécurité dépend impérativement des politiques RLS, des rôles et des contrôles côté base. Aucune clé secrète ne doit être placée dans le dépôt.
7. Des formulations institutionnelles anciennes subsistent dans certains fichiers, notamment « Académie et recherches scientifiques en Nutrition Humaine », alors que le nom actuel retenu est « Académie de Recherche en Nutrition Humaine ». Une harmonisation éditoriale est à planifier sans modifier les éléments historiques non concernés.

## Priorités recommandées
### Priorité 1 — Sécurité et intégrité
- Examiner le schéma Supabase, les politiques RLS de chaque table, les fonctions SQL et les autorisations par rôle.
- Vérifier qu'un utilisateur ne peut ni s'attribuer le rôle administrateur ni approuver ou modifier une demande sans permission.
- Vérifier la protection des données personnelles des bénéficiaires et la journalisation des opérations sensibles.
- Vérifier les règles de numérotation et l'absence de doublons d'attestations.

### Priorité 2 — Fiabilité du site
- Vérifier toutes les destinations des liens et les chemins GitHub Pages.
- Tester le parcours PWA : installation, mise à jour, cache hors ligne et récupération après une ancienne version.
- Contrôler les erreurs JavaScript et les dépendances CDN sur les pages principales.
- Vérifier l'accessibilité mobile, les formulaires et les messages d'erreur.

### Priorité 3 — Référentiel scientifique
- Définir une fiche normalisée pour chaque ressource : titre, auteurs, date, source primaire, DOI/URL, type de preuve, population, limites, statut éditorial et date de révision.
- Séparer clairement contenu pédagogique interne, recommandations officielles, publications externes et contenus en attente de validation.
- Ne jamais présenter une recherche externe comme exhaustive ni une référence non vérifiée comme authentique.

### Priorité 4 — Documentation et cohérence
- Actualiser le README à partir des fonctionnalités réellement testées.
- Harmoniser le nom institutionnel et la devise dans les pages concernées.
- Documenter les dépendances, les variables de configuration et la procédure de déploiement.

## Limites de cet audit
Aucun test d'exécution dans un navigateur, aucun test d'authentification Supabase, aucune requête de données réelles et aucune inspection des politiques RLS n'ont été réalisés dans cette première passe. Les fonctionnalités citées comme présentes ont été repérées dans le code source ; leur fonctionnement effectif reste à tester.

## Journal des modifications
Aucun fichier applicatif n'a été modifié dans cette passe. Ce document constitue un relevé initial ajouté pour tracer les constats et guider les vérifications suivantes.
