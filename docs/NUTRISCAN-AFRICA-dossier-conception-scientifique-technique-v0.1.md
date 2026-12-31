# NUTRISCAN AFRICA
## Dossier de conception scientifique et technique — version 0.1

**Statut :** concept en structuration — non validé, non déployé, non revendiqué comme inédit  
**Porteur envisagé :** ARSNH  
**Infrastructure de données envisagée :** OAIN DATA  
**Périmètre pilote proposé :** Niger et Burkina Faso, sous réserve d'accords d'accès aux données et de validation scientifique  
**Date :** 31 décembre 2026

---

## 1. Résumé exécutif

NUTRISCAN AFRICA est un système d'aide à la surveillance nutritionnelle territoriale conçu pour transformer des données hétérogènes, fragmentées et de qualité variable en signaux de vigilance documentés, explicables et vérifiables.

Sa proposition centrale est de ne jamais confondre :
1. le niveau de signal nutritionnel observé ou estimé ;
2. la qualité et la couverture des données qui soutiennent ce signal ;
3. le niveau de confiance autorisant une interprétation ou une action.

Le système ne remplace ni les enquêtes représentatives, ni les systèmes nationaux d'information sanitaire, ni le jugement des autorités compétentes. Il aide à repérer les lacunes, prioriser les vérifications et documenter les décisions.

## 2. Problème à résoudre

Dans plusieurs contextes, les données utiles à la surveillance nutritionnelle sont dispersées entre enquêtes nationales, enquêtes SMART, systèmes de routine, données de sécurité alimentaire, prix, climat et rapports humanitaires. Elles diffèrent par leur date, leur couverture géographique, leur population cible, leurs définitions, leurs méthodes et leurs droits de réutilisation.

Un tableau de bord classique peut afficher ces données sans rendre suffisamment visibles leurs limites. Une carte de risque peut alors donner une impression de précision supérieure à celle réellement permise par les preuves.

NUTRISCAN AFRICA traite cette faiblesse comme un problème scientifique de provenance, de qualité, de comparabilité et d'incertitude, autant que comme un problème de prédiction.

## 3. Contribution distinctive à tester

La contribution candidate est une architecture de surveillance à deux axes indépendants :

- **Axe A — signal de vigilance territoriale :** intensité et évolution des signaux pertinents pour la nutrition ;
- **Axe B — robustesse de la preuve :** fraîcheur, complétude, provenance, représentativité, comparabilité et cohérence des sources.

Le système produit une matrice de décision plutôt qu'un score unique opaque. Un signal élevé reposant sur des données faibles doit déclencher une vérification, pas une affirmation catégorique.

Cette architecture est une hypothèse de contribution. Son originalité devra être établie par une recherche d'antériorité dans les publications, logiciels, produits et bases de brevets.

## 4. Modules fonctionnels

### M1 — Registre de provenance des données
Pour chaque source : organisme producteur, titre, édition, période de collecte, date de publication, population, territoire, méthode, indicateur, unité, dénominateur, URL ou identifiant documentaire, licence et conditions de réutilisation.

### M2 — Contrôle qualité et comparabilité
Détection des valeurs manquantes, doublons, unités incohérentes, ruptures de séries, dénominateurs incompatibles, géographies non concordantes et métadonnées insuffisantes. Les corrections doivent être traçables et réversibles.

### M3 — Indice de robustesse de la preuve (IRE)
Indice expérimental destiné à résumer la qualité documentaire d'une observation. Dimensions candidates :
- provenance vérifiable ;
- fraîcheur temporelle ;
- couverture et représentativité ;
- complétude des métadonnées ;
- comparabilité des définitions et méthodes ;
- cohérence interne et possibilité de contrôle.

Aucune pondération définitive n'est fixée à ce stade. Les pondérations, seuils et règles de données manquantes seront préenregistrés puis testés avec des experts et des jeux de données documentés. L'IRE ne doit jamais être interprété comme une probabilité statistique de vérité.

### M4 — Signal de vigilance nutritionnelle (SVN)
Agrégation prudente d'indicateurs pertinents, par exemple malnutrition aiguë, malnutrition chronique, diversité alimentaire, insécurité alimentaire, morbidité, couverture des services et facteurs contextuels. Les indicateurs ne seront combinés que si leurs populations, périodes, unités et échelles sont compatibles ou si une méthode explicite justifie leur harmonisation.

Le système doit distinguer observation directe, estimation, projection et proxy contextuel.

### M5 — Moteur d'incertitude et règles d'alerte
Chaque résultat indique les données contributrices, les données absentes, les hypothèses, l'incertitude et les raisons du niveau de vigilance. Une alerte de faible robustesse doit demander une vérification. Aucune alerte automatisée ne doit être présentée comme diagnostic individuel ou décision clinique.

### M6 — Collecte terrain hors connexion
Formulaires mobiles avec identifiant de source, date, zone, contrôle de saisie, consentement si nécessaire et synchronisation différée. La collecte doit respecter les protocoles nationaux, la minimisation des données et la protection des personnes.

### M7 — Génération de notes de décision
Rapport reproductible présentant le signal, la robustesse, les limites, les sources, les vérifications recommandées et l'historique des modifications. L'assistant génératif éventuel ne pourra produire que des synthèses adossées aux données et références enregistrées.

## 5. Cadre de calcul — version de recherche

Le système doit conserver deux sorties distinctes :

- SVN : signal de vigilance, défini par domaine et indicateur ;
- IRE : robustesse documentaire et statistique des preuves disponibles.

Une représentation exploratoire possible est une matrice à quatre quadrants :

| Signal | Robustesse | Interprétation opérationnelle |
|---|---|---|
| Élevé | Élevée | Vigilance étayée ; revue humaine et réponse selon protocoles |
| Élevé | Faible | Signal à confirmer rapidement ; collecte ou vérification prioritaire |
| Faible | Élevée | Pas de signal élevé dans les données disponibles ; surveillance continue |
| Faible | Faible | Information insuffisante ; ne pas conclure à l'absence de risque |

Les catégories « élevé » et « faible » devront être définies par indicateur, contexte et protocole validé. Il est interdit de fixer arbitrairement des seuils universels.

## 6. Données et gouvernance

Sources candidates, sous réserve d'accès, de qualité et de droits :
- enquêtes DHS et MICS ;
- enquêtes SMART et enquêtes nutritionnelles nationales ;
- systèmes nationaux d'information sanitaire ;
- données de sécurité alimentaire et analyses IPC ;
- FAOSTAT et statistiques agricoles ;
- données climatiques et environnementales ;
- prix des denrées et marchés ;
- publications scientifiques et rapports techniques.

Chaque donnée doit conserver sa source, sa licence, sa date, son périmètre et ses limites. Les données individuelles sensibles ne doivent pas être centralisées si des agrégats suffisants permettent l'analyse. Les données personnelles doivent être minimisées, protégées et traitées conformément aux lois applicables et aux autorisations institutionnelles.

OAIN DATA peut servir de registre documentaire et de traçabilité des sources ; il ne constitue pas automatiquement une autorisation de réutiliser les fichiers sources.

## 7. Architecture technique cible

1. **Ingestion contrôlée :** import CSV/XLSX/API et saisie terrain ; aucune collecte web automatisée sans respect des conditions d'utilisation.
2. **Zone brute immuable :** conservation du fichier source, empreinte numérique, date d'acquisition et licence.
3. **Zone normalisée :** dictionnaire d'indicateurs, unités, périodes, géographies et populations.
4. **Moteur qualité :** règles documentées, rapports d'anomalies et journal des corrections.
5. **Moteur analytique :** calculs reproductibles, analyses temporelles et spatiales, estimation de l'incertitude.
6. **API et interface :** tableau de bord, carte, fiches pays/districts et export de rapports.
7. **Mode hors connexion :** collecte locale chiffrée, synchronisation contrôlée et résolution des conflits.
8. **Sécurité :** rôles, moindre privilège, journal d'audit, sauvegardes, chiffrement et tests de sécurité.

Le prototype doit privilégier des composants libres et des formats ouverts. Les choix technologiques définitifs seront arrêtés après un test de faisabilité et de coût.

## 8. Validation scientifique

### Étape 1 — Validation conceptuelle
Revue par nutritionnistes, biostatisticiens, spécialistes SIG, responsables de systèmes d'information sanitaire et représentants des utilisateurs.

### Étape 2 — Validation rétrospective
Utiliser des jeux de données historiques documentés. Simuler ce qui aurait été connu à une date donnée afin d'éviter toute fuite d'information future. Comparer les signaux du système aux résultats de référence disponibles.

### Étape 3 — Validation temporelle et géographique
Tester sur des périodes et territoires non utilisés pour concevoir les règles. Mesurer la stabilité, les erreurs, les fausses alertes et les performances selon la disponibilité des données.

### Étape 4 — Validation opérationnelle
Évaluer compréhension des alertes, délai de vérification, utilité pour les équipes, charge de travail, fonctionnement hors connexion et acceptabilité.

### Mesures minimales
- sensibilité et spécificité lorsque la référence le permet ;
- valeurs prédictives et taux de fausses alertes ;
- calibration si une probabilité est produite ;
- stabilité temporelle et géographique ;
- proportion de résultats accompagnés de preuves traçables ;
- taux de données non comparables correctement bloquées ;
- temps nécessaire pour vérifier un signal ;
- disponibilité et taux de réussite de synchronisation hors ligne.

Le protocole, les critères principaux et les analyses seront définis avant l'évaluation. Les performances ne seront pas annoncées avant les tests.

## 9. Recherche d'antériorité et propriété intellectuelle

Avant toute revendication d'inédit, effectuer des recherches documentées dans :
- Google Patents, WIPO PATENTSCOPE et Espacenet ;
- littérature scientifique (PubMed, Google Scholar, Crossref et bases pertinentes) ;
- logiciels et dépôts publics ;
- plateformes de surveillance nutritionnelle, systèmes d'alerte précoce et outils géospatiaux.

Axes de recherche : nutrition early warning system, nutrition surveillance data quality index, evidence confidence scoring, geospatial malnutrition prediction, offline nutrition surveillance, data provenance public health, uncertainty-aware decision support.

La recherche devra relever les solutions proches, leurs revendications, méthodes, limites et dates. Une analyse de liberté d'exploitation et un avis de spécialiste en propriété industrielle seront nécessaires avant tout dépôt. Le concept général ou un algorithme abstrait ne garantit pas à lui seul une brevetabilité. La protection peut aussi relever du droit d'auteur sur le logiciel, du savoir-faire, des bases de données ou d'une marque, selon les résultats juridiques.

## 10. Risques et garde-fous

- **Biais de données :** documenter les territoires et populations sous-représentés.
- **Fausse précision :** afficher les limites et l'incertitude ; ne pas interpoler silencieusement.
- **Mauvaise comparabilité :** bloquer les agrégations non justifiées.
- **Automatisation abusive :** décision finale réservée aux autorités et professionnels compétents.
- **Confidentialité :** minimisation, contrôle d'accès et agrégation.
- **Dépendance à une source :** conserver plusieurs sources et signaler les divergences.
- **Droits :** ne pas redistribuer une source sans autorisation ou licence adaptée.

## 11. Plan de réalisation prioritaire

**Lot A — Cadrage et antériorité :** cartographie des solutions existantes, entretiens utilisateurs et définition des cas d'usage.

**Lot B — Données pilotes :** sélection de quelques indicateurs et territoires disposant de sources vérifiables ; dictionnaire et registre de provenance.

**Lot C — Prototype analytique :** moteur de qualité, calcul séparé SVN/IRE, matrice de vigilance et rapports explicables.

**Lot D — Évaluation :** tests rétrospectifs, analyse des erreurs, revue indépendante et documentation.

**Lot E — Démonstrateur :** interface web et collecte hors ligne, puis démonstration devant utilisateurs et partenaires.

## 12. Critères de passage en compétition

Le projet ne sera présenté comme innovation mature que si nous disposons de :
1. une recherche d'antériorité traçable ;
2. une différence technique précisément formulée ;
3. un prototype qui fonctionne ;
4. des données dont l'utilisation est autorisée ;
5. une validation reproductible ;
6. des résultats et limites honnêtement rapportés ;
7. une démonstration d'utilité auprès d'utilisateurs ;
8. une stratégie de protection et de transfert réaliste.

---

**Décision de conception :** développer d'abord un démonstrateur centré sur la séparation explicite entre signal nutritionnel et robustesse de la preuve. La prédiction avancée et l'extension continentale ne seront ajoutées qu'après validation de ce noyau.
