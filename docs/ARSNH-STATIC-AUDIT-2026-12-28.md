# ARSNH — Rapport de contrôle statique ciblé
**Date :** 28 décembre 2026  
**Dépôt :** `moussboukarysabiou-max/arsnh`  
**Branche consultée :** branche par défaut  
**Périmètre :** points d'entrée PWA, navigation du portail, ressources centrales et cohérence du service worker.

## 1. Résultats vérifiés dans les fichiers du dépôt

| Élément | Constat | Interprétation |
|---|---|---|
| `index.html` | Présent, titre institutionnel correct, manifest et service worker référencés | Point d'entrée identifié |
| `manifest.json` | Présent, scope et start_url `/arsnh/`, icônes 192 et 512 déclarées | Configuration PWA cohérente sur ces champs |
| `icon-192.png` et `icon-512.png` | Les deux fichiers existent dans le dépôt | Les icônes déclarées sont présentes |
| `service-worker.js` | Présent, cache applicatif nommé `arsnh-offline-v19` | Version de cache identifiée |
| `portail-arsnh.html` | Présent | Portail institutionnel repéré |
| `formations.html` | Présent, fichier volumineux | Nécessite tests fonctionnels dédiés |
| `data-hub.html` | Présent | Hub de données repéré |
| `laboratoire-donnees.html` | Présent, fichier volumineux | Nécessite tests sur import, calculs et export |
| `nutri-intelligence-africa.html` | Présent | Produit documentaire repéré |
| `observatoire-donnees-afrique.html` | Présent | Observatoire repéré |
| `nutri-stat-africa.html` | Présent | Parcours statistique repéré |
| `arsnh-evidence-africa.html` | Présent | Parcours de recherche documentaire repéré |
| `plateforme-attestations.html` | Présent | Application d'attestations repérée |

Les tailles de fichiers et les présences ont été contrôlées via l'API GitHub. Cela ne démontre pas que toutes les interactions métier fonctionnent.

## 2. Anomalie documentaire corrigée

Le fichier `service-worker.js` portait un commentaire d'en-tête « version 9 », alors que la constante de cache définissait `arsnh-offline-v19`. Le commentaire a été corrigé pour indiquer le cache applicatif v19.

Cette correction ne change ni le nom du cache, ni les règles de précache, ni le comportement d'installation ou de mise à jour.

## 3. Contrôles de syntaxe partiels

Pour les pages examinées (`index.html`, `portail-arsnh.html`, `nutri-intelligence-africa.html`, `observatoire-donnees-afrique.html`, `nutri-stat-africa.html`, `arsnh-evidence-africa.html`), le nombre de balises ouvrantes `<script>` correspond au nombre de fermetures `</script>`.

Ce contrôle lexical simple ne remplace pas un parseur HTML, ESLint, des tests unitaires ni un test navigateur.

## 4. Contrôles non encore réalisés

- Validation exhaustive de toutes les URL locales référencées par chaque page.
- Exécution complète du précache du service worker sur le site publié.
- Vérification du comportement de mise à jour `SKIP_WAITING` et du bandeau d'actualisation.
- Test hors ligne réel sur navigateur mobile et ordinateur.
- Tests des formulaires, imports, analyses, exports et intégrations externes.
- Tests de sécurité de la plateforme Supabase et des attestations.
- Tests d'accessibilité et de performance.
- Vérification navigateur après le dernier commit.

## 5. Décision

Le dépôt contient bien les principaux composants examinés et une incohérence documentaire du service worker a été corrigée. Il n'est pas possible, à partir de ces seuls contrôles statiques, de certifier que l'ensemble du site fonctionne à 100 %.

La prochaine campagne doit prioriser : (1) vérification des URL et du précache, (2) tests fonctionnels du laboratoire de données et des formations, (3) tests PWA sur appareils, (4) audit Supabase avant toute évolution de l'espace chercheurs.
