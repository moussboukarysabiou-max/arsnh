# NUTRISCAN AFRICA — Étude préliminaire de l'état de l'art et de différenciation v0.1

**Date :** 31 décembre 2026  
**Statut :** analyse documentaire préliminaire, non exhaustive  
**Objet :** identifier les solutions voisines, les recouvrements fonctionnels et les hypothèses de différenciation à vérifier avant toute revendication de nouveauté ou démarche de propriété intellectuelle.

## 1. Conclusion exécutive

NUTRISCAN AFRICA se situe à l'intersection de plusieurs domaines déjà couverts par des outils établis : surveillance nutritionnelle, systèmes d'information sanitaire, classification de l'insécurité alimentaire, veille des marchés et de la sécurité alimentaire, collecte mobile, tableaux de bord et détection statistique d'anomalies.

Il serait donc incorrect de présenter comme inédites, prises isolément, les fonctions suivantes :
- cartographier des indicateurs nutritionnels ;
- importer des données CSV ;
- afficher des tableaux de bord ;
- collecter des données hors ligne ;
- suivre des tendances temporelles ;
- détecter des valeurs atypiques ;
- produire des rapports d'aide à la décision.

La piste de différenciation la plus défendable à étudier est une **chaîne intégrée et traçable d'évaluation de la preuve territoriale**, qui sépare explicitement :
1. la qualité et la robustesse documentaire des données ;
2. le signal statistique ou nutritionnel observé ;
3. le degré de comparabilité entre sources et territoires ;
4. le niveau de vérification nécessaire avant décision.

Cette combinaison n'est pas déclarée nouvelle à ce stade. Elle constitue une hypothèse de contribution à comparer avec les produits, publications et brevets existants.

## 2. Paysage des solutions voisines

Les références ci-dessous sont des points de départ connus et des liens institutionnels à examiner. Cette liste n'est pas une recherche exhaustive et les fonctionnalités exactes doivent être vérifiées sur les versions et documentations en vigueur.

| Solution / organisme | Domaine principal | Recouvrement avec NUTRISCAN | Espace de différenciation possible |
|---|---|---|---|
| DHIS2 — https://dhis2.org/ | Systèmes d'information sanitaire, collecte, agrégation, visualisation et analyse | Import/gestion de données, indicateurs, tableaux de bord, cartographie et surveillance | Ajouter une couche explicite d'admissibilité, de traçabilité et de fiabilité documentaire des preuves multi-sources, sans remplacer le SIS national |
| IPC — https://www.ipcinfo.org/ | Analyse et classification de l'insécurité alimentaire aiguë et de la malnutrition aiguë | Analyse territoriale, convergence des preuves, classification et décision | Ne pas reproduire la classification IPC ; étudier un outil complémentaire de contrôle de provenance, qualité, comparabilité et suivi des signaux avant analyse experte |
| WFP HungerMap LIVE — https://hungermap.wfp.org/ | Suivi de la faim et de la sécurité alimentaire à partir de multiples sources | Surveillance territoriale, données contextuelles, cartographie et visualisation | Étudier la traçabilité granulaire de chaque observation, la qualification des incertitudes et les règles de non-comparabilité |
| FAO GIEWS — https://www.fao.org/giews/ | Veille sur les récoltes, l'offre alimentaire et les marchés | Données de contexte, alertes, suivi temporel et analyse territoriale | Lier explicitement contexte alimentaire et données nutritionnelles tout en conservant leurs unités, populations et niveaux de preuve distincts |
| UNICEF Data / Nutrition — https://data.unicef.org/topic/nutrition/ | Statistiques et indicateurs de nutrition de l'enfant et de la mère | Référentiels d'indicateurs, séries comparables, visualisation et données multi-pays | Apporter une couche de contrôle opérationnel de la documentation et de l'aptitude d'une observation à être utilisée dans une analyse donnée |
| OMS Global Health Observatory — https://www.who.int/data/gho | Indicateurs sanitaires mondiaux et métadonnées | Séries temporelles, définitions d'indicateurs, comparaisons pays | Contrôle local et granulaire de la qualité, de la période, de la représentativité et de la compatibilité de jeux de données hétérogènes |
| SMART Methodology — https://smartmethodology.org/ | Méthodologie d'enquêtes nutritionnelles et mortalité | Qualité méthodologique, enquête, plausibilité et interprétation | Complément numérique de suivi des preuves et de leurs métadonnées ; ne pas prétendre remplacer les contrôles SMART ou les enquêteurs |
| KoboToolbox — https://www.kobotoolbox.org/ | Collecte mobile, formulaires et collecte hors ligne | Collecte de terrain et fonctionnement en connectivité limitée | Ne pas revendiquer la collecte hors ligne comme nouveauté ; se concentrer sur l'analyse de la preuve après collecte et la traçabilité |
| FEWS NET — https://fews.net/ | Alerte précoce et analyse de la sécurité alimentaire | Croisement de données, suivi des facteurs de risque, analyse et alerte | Étudier un protocole spécifique de fiabilité documentaire des données nutritionnelles et la séparation du signal et de la confiance |

## 3. Ce qui ne peut pas être revendiqué comme nouveauté isolée

Les caractéristiques suivantes sont des fonctions courantes ou déjà présentes dans des systèmes existants :
- tableaux de bord et cartes géographiques ;
- visualisation d'indicateurs nutritionnels ;
- import CSV ou Excel ;
- collecte hors ligne ;
- détection de tendances ou d'anomalies ;
- alertes sur dépassement de seuil ;
- croisement de données climatiques, alimentaires, sanitaires ou économiques ;
- génération de rapports ;
- utilisation d'algorithmes statistiques ou d'intelligence artificielle.

Elles peuvent être intégrées au produit, mais ne suffisent pas à établir une invention nouvelle.

## 4. Hypothèse de contribution à examiner

### 4.1. Chaîne de qualification de la preuve territoriale

NUTRISCAN pourrait organiser chaque observation et chaque source au moyen d'un processus explicite :

1. **Admissibilité** : origine identifiable, document source, autorisation d'usage et provenance.
2. **Complétude documentaire** : période, territoire, population, définition, unité, dénominateur, méthode et plan d'échantillonnage.
3. **Qualité technique** : formats, doublons, valeurs manquantes, cohérence, unités et contrôles de plage.
4. **Comparabilité** : compatibilité des définitions, populations, périodes, méthodes, résolutions géographiques et dénominateurs.
5. **Analyse du signal** : tendance, rupture ou anomalie statistique, avec méthode et hypothèses explicites.
6. **Vérification** : statut de contrôle, demande de confirmation, revue experte et historique des décisions.
7. **Décision** : restitution des éléments probants et limites, sans transformer automatiquement un signal en alerte officielle.

### 4.2. Deux axes séparés

L'architecture IFANT maintient deux axes distincts :

- **IRE — Indice de robustesse de la preuve** : décrit la qualité de la documentation et la traçabilité. Il ne mesure pas à lui seul la véracité d'une valeur.
- **SVN — Signal de vigilance nutritionnelle** : décrit un signal observé selon une méthode statistique et un contexte déterminés. Il ne constitue pas en lui-même une alerte sanitaire.

Un signal fort et une preuve fragile doivent conduire à une demande de vérification, pas à une affirmation de risque confirmé. Une preuve bien documentée sans signal statistique ne signifie pas absence de risque.

### 4.3. Hypothèses à tester face à l'état de l'art

- Existe-t-il déjà un produit qui calcule un score de qualité de preuve nutritionnelle au niveau de chaque observation, et non uniquement un score de qualité global d'enquête ?
- Existe-t-il un système qui conserve deux axes indépendants, robustesse documentaire et signal territorial, dans une matrice explicable ?
- Les contrôles de comparabilité bloquent-ils automatiquement les agrégations ou comparaisons méthodologiquement incompatibles ?
- L'historique de vérification et les décisions expertes sont-ils reliés à chaque signal et à chaque version des données ?
- Cette chaîne intégrée apporte-t-elle une amélioration mesurable de la réduction des faux signaux, du temps de revue ou de la traçabilité ?

Ces questions doivent guider la recherche de brevets et d'articles.

## 5. Positionnement recommandé

Formulation provisoire :

> NUTRISCAN AFRICA est un système d'aide à l'analyse et à la qualification des preuves nutritionnelles territoriales. Il vise à améliorer la traçabilité, la comparabilité et l'interprétation prudente de données hétérogènes en séparant la robustesse documentaire des signaux statistiques observés et en organisant leur vérification avant décision.

Éviter les formulations :
- « première plateforme africaine » ;
- « première IA nutritionnelle » ;
- « système prédictif inédit » ;
- « alerte précoce garantie » ;
- « technologie brevetable » ;
tant que les recherches et validations correspondantes ne sont pas achevées.

## 6. Recherche d'antériorité à conduire

### 6.1. Brevets

Bases à interroger :
- WIPO PATENTSCOPE : https://patentscope.wipo.int/
- Espacenet : https://worldwide.espacenet.com/
- Google Patents : https://patents.google.com/
- OAPI : https://oapi.int/ — vérifier les procédures et registres pertinents.
- ARIPO : https://www.aripo.org/ — vérifier les procédures et registres pertinents.

Combinaisons de recherche initiales :
- nutrition surveillance data quality scoring system
- nutrition early warning data provenance
- food security evidence reliability index
- health data quality and comparability territorial dashboard
- nutrition indicator anomaly detection multi-source data
- data provenance confidence score public health surveillance
- evidence grading geospatial health decision support
- nutrition surveillance source quality metadata validation

Les recherches doivent inclure les synonymes anglais et français, les familles de brevets, les classifications pertinentes et les revendications, pas seulement les titres.

### 6.2. Publications scientifiques

Bases et sources :
- PubMed : https://pubmed.ncbi.nlm.nih.gov/
- Europe PMC : https://europepmc.org/
- Crossref : https://search.crossref.org/
- Google Scholar : https://scholar.google.com/
- WHO IRIS : https://iris.who.int/
- FAO Knowledge Repository : https://openknowledge.fao.org/

Axes :
- data quality frameworks for public health surveillance ;
- provenance and uncertainty in health data integration ;
- nutrition surveillance and early warning systems ;
- comparability of nutrition indicators across surveys ;
- robust anomaly detection in sparse time series ;
- evidence grading and decision support in food security.

### 6.3. Logiciels et produits

Comparer les fonctionnalités, les modèles de données, les métadonnées, les contrôles, les règles d'agrégation, la gestion des incertitudes, les validations humaines et les exports de DHIS2, IPC, HungerMap LIVE, GIEWS, SMART, KoboToolbox, FEWS NET, UNICEF et OMS.

## 7. Protection intellectuelle : stratégie prudente

La protection doit être examinée séparément pour :
- **Droit d'auteur** : code, documentation, interface, supports originaux.
- **Marque** : nom NUTRISCAN AFRICA, logo et signes distinctifs, sous réserve de disponibilité et de recherche d'antériorité.
- **Brevet** : uniquement si une solution technique répond aux critères applicables de nouveauté, d'activité inventive et d'application industrielle dans les juridictions concernées. Un simple score, une méthode mathématique ou une règle de gestion abstraite ne sont pas automatiquement brevetables.
- **Secret des affaires** : paramètres, procédures ou savoir-faire qui peuvent raisonnablement rester confidentiels.
- **Preuve de date et titularité** : conserver versions datées, auteurs, contributions, décisions et preuves de développement.

Ne pas publier de détails techniques sensibles avant d'avoir examiné les conséquences sur la nouveauté et la stratégie de dépôt avec un conseil en propriété industrielle. Vérifier aussi les règles OAPI/ARIPO et les pays ciblés.

## 8. Programme de validation de la différenciation

| Étape | Travail | Livrable |
|---|---|---|
| A | Recherche brevets et familles de brevets | Tableau d'antériorités avec numéros, dates, titulaires, revendications et statut |
| B | Revue systématique ciblée de publications | Bibliographie avec critères d'inclusion et synthèse |
| C | Analyse fonctionnelle des logiciels | Matrice comparative vérifiée, captures et références datées |
| D | Formalisation de la contribution | Description technique de ce qui est réellement nouveau par rapport aux antériorités |
| E | Évaluation de faisabilité IP | Avis d'un conseil en propriété industrielle |
| F | Validation expérimentale | Comparaison à des méthodes de référence et mesure de performance opérationnelle |

Indicateurs d'évaluation possibles :
- taux d'observations bloquées pour métadonnées insuffisantes ;
- accord entre évaluateurs sur les dimensions IRE ;
- proportion de comparaisons incompatibles correctement bloquées ;
- sensibilité, spécificité et taux de fausses alertes du détecteur, lorsque des données de référence existent ;
- délai de vérification ;
- proportion de signaux dont la source, la méthode et la décision sont entièrement retraçables ;
- utilité perçue par les analystes et responsables de programmes.

## 9. Décision à ce stade

**État de la preuve :** l'espace fonctionnel est concurrentiel et plusieurs briques sont déjà connues. La différenciation potentielle réside davantage dans l'intégration méthodologique, la traçabilité et les mécanismes de blocage de comparaisons non valides que dans la cartographie, l'IA ou la détection d'anomalies prises isolément.

**Niveau de certitude :** préliminaire. Les liens institutionnels sont des points d'entrée de recherche ; les pages, versions, fonctionnalités et documents de brevet n'ont pas encore été vérifiés dans cette étude. Aucune conclusion de nouveauté, de liberté d'exploitation ou de brevetabilité n'est formulée.

**Prochaine décision :** mener une recherche ciblée, source par source, dans les bases de brevets et la littérature scientifique, puis réviser cette analyse avec les références exactes et les revendications pertinentes.
