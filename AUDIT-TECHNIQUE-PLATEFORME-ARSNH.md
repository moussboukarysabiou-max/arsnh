# ARSNH — Audit technique de la plateforme

**Date de l'audit documentaire :** 26 décembre 2026  
**Périmètre :** dépôt GitHub public, branche `main`, pages HTML, scripts, workflows et migrations SQL versionnées.  
**Nature :** audit statique du code source. Il ne remplace pas des tests authentifiés sur les services en production.

## 1. Résumé exécutif

L'architecture de navigation est organisée autour de huit pôles. Le portail central référence les pages HTML publiques du dépôt. La suite de ce chantier doit distinguer quatre états : code présent, migration SQL versionnée, migration réellement appliquée à Supabase, et fonctionnalité testée en production. Seuls les deux premiers peuvent être établis par lecture du dépôt.

## 2. Éléments vérifiés dans le code

### Authentification et attestations
- `plateforme-attestations.html` utilise Supabase Auth et lit la table `arsnh_access_roles` pour déterminer les rôles actifs `admin` et `department_manager`. Le commentaire du code indique explicitement que `profiles.role` n'est pas une source d'autorité.
- Les migrations versionnées contiennent des fonctions d'autorisation, des politiques RLS pour les espaces pédagogiques, ainsi que des fonctions RPC de demande et de vérification d'attestation.
- `demande-attestation.html` utilise les fonctions RPC `submit_attestation_request`, `get_my_issued_attestations` et `verify_arsnh_certificate_public`.
- Le générateur PDF cherche à intégrer le logo et la signature institutionnelle avant le téléchargement. La présence et la validité de l'image de signature, son autorisation d'utilisation et le rendu réel du PDF doivent être testés sur la version publiée.

### Crédits IA
- Une migration dédiée expose `arsnh_ai_admin_list_topups`, qui exige un utilisateur authentifié et la fonction `is_arsnh_admin()`.
- Le panneau administratif utilise cette RPC et les fonctions de validation des rechargements. Cela ne prouve pas que toutes les migrations nécessaires ont été exécutées dans le projet Supabase actuellement connecté.

### Assistant scientifique
- Le Worker `workers/acsp-worker.js` limite les requêtes à une origine CORS configurée et à la route `POST /api/assist`.
- Il interroge plusieurs sources documentaires et construit un dossier de preuves avant la génération.
- Le contrôle CORS n'est pas une authentification : un client HTTP non navigateur peut fabriquer un en-tête Origin. Le code audité ne montre pas de limitation de débit par utilisateur ou adresse IP. Il faut donc prévoir authentification, quotas côté serveur, limitation de débit et suivi des coûts avant d'ouvrir largement l'accès.

### Gestion commerciale
- `gestion-commerciale-arsnh.html` enregistre commandes et mouvements financiers dans `localStorage`. Le texte de l'interface indique que ces données restent sur le navigateur et ne sont pas synchronisées entre appareils.
- Cet outil doit être considéré comme un registre local mono-navigateur, pas comme une comptabilité partagée, une base centrale ou un outil multi-utilisateur sécurisé. Ne pas y stocker des données personnelles ou financières sensibles sans migration vers un backend avec authentification, autorisations et sauvegardes.

### Laboratoire et données
- Le laboratoire de données fonctionne principalement dans le navigateur et prévoit des imports et exports locaux.
- Les résultats doivent être vérifiés par jeux de tests statistiques de référence, notamment pour les données manquantes, petits effectifs, hypothèses, modèles et exports. Une interface riche ne suffit pas à certifier la validité statistique de chaque méthode.

## 3. Points qui exigent un accès au service ou des tests réels

Les éléments suivants ne peuvent pas être confirmés par le seul dépôt :
1. État réel des migrations appliquées à Supabase et cohérence du schéma en production.
2. Rôle effectif du compte administrateur, accès permanent gratuit aux outils IA et exemptions de crédits.
3. Règles RLS effectives, politiques de stockage et tests inter-comptes.
4. Exécution réelle des RPC d'attestation, vérification des paiements et génération PDF signée.
5. Présence de tous les secrets requis dans Cloudflare, absence de fuite et fonctionnement du Worker.
6. Quotas IA, résistance aux appels abusifs, coûts et disponibilité des fournisseurs.
7. Synchronisation, sauvegarde et restauration des données commerciales.
8. Validité des calculs statistiques par comparaison à des résultats de référence.
9. Publication GitHub Pages finale et tests de navigation sur le site réellement déployé.

Aucune migration SQL n'est déclarée appliquée sur la base distante dans ce rapport. Aucun secret, mot de passe, clé privée ou jeton ne doit être ajouté au dépôt.

## 4. Contrôles automatisés ajoutés

- `tests/navigation-integrity.cjs` vérifie les références locales `href`, `src` et `poster` présentes dans les pages HTML.
- `.github/workflows/quality-platform.yml` lance le contrôle des références locales et la vérification syntaxique des fichiers JavaScript lors des modifications de pages, scripts ou styles.

Le résultat de ces tests doit être lu dans GitHub Actions après exécution. L'ajout d'un test ne signifie pas que le test a déjà réussi.

## 5. Plan de clôture fonctionnelle

| Domaine | Condition de clôture |
|---|---|
| Supabase / rôles | migrations appliquées, tests admin/manager/apprenant/anon et tests négatifs |
| Attestations | demande, éligibilité, paiement confirmé, PDF signé, QR vérifiable |
| Crédits IA | exemption admin vérifiée côté serveur, consommation atomique, quotas et validation |
| ACSP | authentification/limitation de débit, sources traçables, contrôle des coûts |
| Data Hub / OAIN | sources accessibles, dates, licences, provenance et erreurs gérées |
| Laboratoire | jeux de référence, tests de non-régression et exports vérifiés |
| Services commerciaux | backend multi-utilisateur, droits, sauvegardes et journal d'audit |
| Publication | workflows verts et parcours critiques vérifiés sur le site public |

## 6. Recommandation de sécurité

Ne pas modifier les politiques SQL de production à l'aveugle. La prochaine intervention sur Supabase doit commencer par un diagnostic en lecture seule du schéma et des migrations, puis par des tests de permissions sur des comptes distincts. Les clés `service_role` et les secrets fournisseurs doivent rester exclusivement côté serveur.
