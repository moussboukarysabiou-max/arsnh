# NUTRISCAN TRUST 2.0 — Architecture de signature et de vérification

**Version documentaire :** 0.1 — 31 décembre 2026  
**Statut :** un prototype expérimental de signature et vérification Ed25519 locale v0.1 est publié (`nutriscan-trust-v2.html` et `nutriscan-trust-verifier.html`). Le registre de confiance, la révocation, l’horodatage tiers, l’interopérabilité JCS certifiée et l’audit de sécurité ne sont pas implémentés.  
**Compatibilité :** TRUST v1 reste un dossier d'empreintes SHA-256 locales.

## 1. Objectif

Faire évoluer la preuve locale vers un paquet vérifiable hors ligne, permettant à un tiers de contrôler :
- l'intégrité du fichier source ;
- l'intégrité du manifeste de traitement ;
- la possession de la clé privée ayant signé le manifeste ;
- la correspondance entre la clé publique présentée et une clé publique de confiance obtenue par un canal indépendant.

La signature ne rend pas vraies les données. Elle permet d'identifier si le manifeste signé a été altéré et si la signature correspond à la clé publique utilisée.

## 2. Modèle de preuve proposé

Le paquet v2 est un objet JSON avec les champs :
- `schema: "nutriscan.trust-proof.v2"`
- `createdAtClient` : date déclarée par l'ordinateur, non certifiée ;
- `source` : nom informatif, taille en octets et SHA-256 du fichier exact ;
- `trace` : version de schéma, SHA-256 du journal TRACE exact ;
- `method` : version du prototype, version de méthode, paramètres et limites ;
- `signer` : identifiant de clé, algorithme et empreinte SHA-256 de la clé publique ;
- `signature` : signature du manifeste canonique.

Les octets du fichier source et le journal TRACE complet peuvent être joints au paquet selon le niveau de confidentialité. Le paquet ne doit pas contenir automatiquement des données individuelles sensibles.

Schéma JSON initial du paquet : [`docs/schemas/nutriscan-trust-proof-v2.schema.json`](schemas/nutriscan-trust-proof-v2.schema.json). Ce schéma contrôle la structure, pas la validité cryptographique.

## 3. Algorithme cryptographique proposé

- Hachage : SHA-256.
- Signature : Ed25519 via Web Crypto lorsque le navigateur cible le prend en charge.
- Encodage : Base64URL sans remplissage pour les champs binaires du manifeste.
- Manifeste signé : JSON canonique selon une règle versionnée et testée (RFC 8785/JCS à évaluer et implémenter avant production).
- Signature : calculée sur les octets UTF-8 exacts du manifeste canonique, en excluant le champ signature lui-même.

**Important :** ne pas signer `JSON.stringify()` sans sérialisation canonique définie. L'ordre des propriétés, les nombres et l'encodage peuvent sinon créer des divergences entre implémentations.

## 4. Cycle de vie des clés

### Création
- Génération locale d'une paire Ed25519 non exportable pour la clé privée lorsque le navigateur le permet.
- Export de la clé publique et de son empreinte.
- Si une sauvegarde de clé privée est proposée, elle doit être chiffrée par une phrase secrète avec une KDF appropriée et un chiffrement authentifié. Aucun secret en clair dans le stockage navigateur.

### Utilisation
- Déverrouillage explicite par l'utilisateur.
- Signature d'un manifeste après affichage du résumé et des empreintes.
- Aucune signature automatique en arrière-plan.

### Révocation et rotation
- Identifiant de clé stable, date d'activation, date de révocation et motif.
- Un registre de confiance doit publier les clés publiques, leurs périodes de validité et révocations.
- Une clé révoquée ne doit pas être considérée comme valide pour une signature postérieure à la date de révocation. La date de signature n'étant pas certifiée sans horodatage de confiance, les cas litigieux restent indéterminés.

## 5. Vérification indépendante

Le vérificateur doit :
1. valider le schéma et les champs requis ;
2. recalculer SHA-256 du fichier source fourni ;
3. recalculer le hash du journal TRACE fourni ;
4. reconstruire exactement le manifeste canonique ;
5. vérifier la signature Ed25519 ;
6. comparer l'empreinte de la clé publique avec une clé de confiance obtenue indépendamment ;
7. afficher distinctement intégrité, validité cryptographique, confiance dans la clé et statut de révocation.

Aucun badge unique « certifié » ne doit fusionner ces états.

## 6. Registre de preuves — architecture cible

Le registre ne doit pas être une blockchain par défaut. Un registre append-only contrôlé, avec journal d'audit, signatures de service, sauvegardes et publication de racines de Merkle peut être plus simple à auditer et moins coûteux.

API conceptuelle :
- `POST /v2/proofs` : dépôt du manifeste signé et des métadonnées minimales ;
- `GET /v2/proofs/{proof_id}` : récupération d'une preuve publique autorisée ;
- `GET /v2/keys/{key_id}` : clé publique, période de validité et statut ;
- `GET /v2/revocations` : liste signée des révocations ;
- `GET /v2/registry/checkpoint` : dernier checkpoint signé du registre.

Le registre ne doit pas recevoir de données nutritionnelles individuelles ou de microdonnées par défaut. Un dépôt de hash et de métadonnées minimales est préférable.

## 7. Menaces et contrôles

| Menace | Contrôle requis | Limite résiduelle |
|---|---|---|
| Fichier modifié après collecte | SHA-256 des octets originaux | N'authentifie pas la collecte |
| Manifeste modifié | Signature Ed25519 | Dépend de la protection de la clé |
| Clé publique substituée | Empreinte publiée par canal indépendant | Vérification humaine / PKI nécessaire |
| Clé privée volée | Protection locale, rotation, révocation | Compromission antérieure difficile à dater |
| Horloge locale falsifiée | Horodatage tiers ou checkpoint signé | Coût et dépendance au tiers |
| Administrateur modifie le registre | Journal append-only, checkpoints, audit externe | Gouvernance et audit indispensables |
| Données personnelles exposées | Minimisation, contrôle d'accès, chiffrement | Risque résiduel de réidentification |

## 8. Critères d'acceptation avant production

- Vérification réussie sur au moins deux implémentations indépendantes.
- Vecteurs de test cryptographiques publics et reproductibles.
- Rejet de toute altération du fichier, manifeste, signature ou clé.
- Tests de rotation et révocation de clés.
- Tests de récupération après perte de clé.
- Revue de sécurité indépendante et analyse de protection des données.
- Horodatage fiable ou affichage explicite « date déclarée par le client ».
- Documentation de gouvernance du registre et procédure d'incident.

## 9. État réel du prototype et du pilote registre

### Prototype local TRUST v2
- Une interface locale de signature Ed25519 est publiée dans `nutriscan-trust-v2.html`.
- Un vérificateur indépendant est publié dans `nutriscan-trust-verifier.html`.
- Le coffre de clé local utilise PBKDF2-SHA-256 et AES-256-GCM.
- Le manifeste utilise une canonicalisation JSON personnalisée et versionnée, non certifiée RFC 8785/JCS.
- Le contrôle statique GitHub Actions et le déploiement Pages ont été observés réussis sur les commits documentés dans le journal des versions.
- Les essais réels multi-navigateurs, la revue de sécurité et l'interopérabilité avec une seconde implémentation ne sont pas attestés.

### Pilote privé du registre
- Un schéma SQL de conception est publié dans `docs/sql/NUTRISCAN-TRUST-registre-prive-schema-v0.1.sql`.
- Des contrôles structurels en lecture seule et une recette sécurité sont publiés.
- Le schéma n'a pas été appliqué à Supabase. Aucun endpoint, registre serveur, compte vérifié, révocation effective ou checkpoint n'est déployé.
- Le projet Supabase ARSNH n'a pas été modifié dans cette étape.

Ces éléments ne constituent ni une certification, ni une validation scientifique, ni une attestation d'identité. Le registre ne doit pas être ouvert avant déploiement dédié, tests d'accès négatifs, revue indépendante et validation de la gouvernance.

La version actuelle fournit des empreintes SHA-256 locales dans `nutriscan.trust-proof.v1`. Elle ne fournit pas encore :
- de signature Ed25519 ;
- de coffre ou de gestion sécurisée de clés ;
- de vérificateur de signature indépendant ;
- de révocation ;
- d'horodatage qualifié ;
- de registre central ou append-only.

La présente spécification ne doit pas être présentée comme une preuve signée opérationnelle.

## 10. Propriété intellectuelle

SHA-256, Ed25519, les manifestes signés et les registres append-only sont des techniques connues. Toute revendication d'invention doit porter sur une contribution technique spécifique démontrée, faire l'objet d'une recherche d'antériorités et d'une analyse par un professionnel de la propriété industrielle.
