# NUTRISCAN AFRICA — Journal des versions

## TRUST 2.0 — conception
- Ajout de l'architecture cible pour signature Ed25519, manifeste canonique, vérification indépendante, cycle de vie des clés et registre append-only.
- Ajout du modèle de menace et des règles de gouvernance/confidentialité.
- Ces éléments sont des spécifications de conception : aucune signature numérique, gestion de clés, révocation ou registre n'est encore implémenté.
- Correction d'une assertion statique devenue obsolète après le passage au hash des octets originaux.

## 0.1.4 — 31 décembre 2026
### NUTRISCAN TRUST — empreintes SHA-256 locales
- Ajout d'un export de preuve contenant une empreinte SHA-256 des octets exacts du fichier importé et une empreinte SHA-256 du dossier TRACE.
- Ajout d'une spécification de portée, de limites cryptographiques, de sécurité et de recette.
- Renforcement des assertions statiques pour contrôler la présence de Web Crypto et les avertissements de portée.

### Limites et vérifications
- Le hash source n'est pas le hash binaire du fichier original ; il porte sur une représentation JSON reconstruite.
- Aucune signature, identité vérifiée, autorité d'horodatage ou conservation inviolable n'est fournie.
- Les empreintes ne prouvent ni l'origine ni la véracité des données.
- Tests réels en navigateur et recalcul indépendant des empreintes encore à effectuer.


## 0.1.3 — 31 décembre 2026
### NUTRISCAN TRACE — traçabilité locale
- Ajout d'un journal local des événements d'import, d'association des colonnes, de normalisation, d'évaluation IRE et d'examen SVN.
- Ajout d'une traçabilité par ligne : numéro de ligne source, champs sélectionnés, valeurs normalisées et indicateurs de qualité.
- Ajout de l'export JSON TRACE et intégration du dossier de traçabilité complet au rapport IFANT JSON.
- Ajout de la spécification fonctionnelle et des contrôles de régression associés.
- Avertissement explicite sur les données potentiellement sensibles présentes dans les valeurs brutes sélectionnées.

### Limites et vérifications
- TRACE est un journal descriptif local, modifiable et non signé.
- Aucun hash cryptographique, horodatage tiers, identité vérifiée ou registre append-only n'est implémenté.
- Le code et les assertions statiques ne remplacent pas les tests en navigateur réel.
- La recette fonctionnelle et la revue de protection des données restent à effectuer.

## 0.1.2 — 31 décembre 2026
### Préparation de la validation exploratoire
- Ajout d'un jeu de données synthétiques multi-territoires : 42 observations et quatre profils (stable, anomalie isolée, donnée manquante, série courte).
- Ajout d'un protocole de validation exploratoire IFANT avec huit scénarios et critères d'acceptation préliminaires.
- Renforcement du script de contrôle : intégrité du jeu synthétique, seuil minimal de série, cas MAD nul, exports et champs du passeport.
- Extension des déclencheurs GitHub Actions au jeu de données synthétiques.

### Vérifications
- Fichiers et contenus relus depuis GitHub après publication.
- Aucune exécution réussie du workflow NUTRISCAN 0.1.2 n'est encore attestée.
- Scénarios du protocole non exécutés dans un navigateur réel ; aucune performance statistique ou opérationnelle n'est revendiquée.

## 0.1.1 — 31 décembre 2026
### Corrections et intégration
- Import du Passeport JSON dans le prototype IFANT.
- Conservation des métadonnées du passeport dans le rapport IFANT.
- Maintien explicite de la cotation IRE manuelle.
- Correction d'une séquence de saut de ligne dans le script principal après intégration de l'import.

### Vérifications
- Contrôles statiques ciblés consignés dans le rapport d'intégration.
- Script Node de contrôle syntaxique et workflow GitHub Actions ajoutés.
- Exécution du workflow GitHub non confirmée à la date de cette note.
- Tests sur navigateurs et appareils réels non réalisés dans le cadre de cette livraison.

## 0.1.0 — Prototype initial
- Import CSV local et détection des colonnes.
- Contrôles de qualité des données.
- Cotation documentaire IRE avec règles de blocage.
- Signal statistique SVN exploratoire sur séries.
- Matrice IFANT et exports JSON/CSV.
- Générateur autonome de Passeport de preuve et export JSON.
- Documentation scientifique, technique et guides associés.

## Statut
Les versions 0.1.x sont des versions expérimentales. Aucune ne constitue une validation scientifique, une certification institutionnelle ou une preuve de brevetabilité.
