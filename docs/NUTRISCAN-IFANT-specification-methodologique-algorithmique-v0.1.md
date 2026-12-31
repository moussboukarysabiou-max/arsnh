# IFANT — Spécification méthodologique et algorithmique v0.1
## Indice de Fiabilité et d'Alerte Nutritionnelle Territoriale

**Projet :** NUTRISCAN AFRICA  
**Statut :** spécification de recherche — non validée cliniquement ou opérationnellement  
**Version :** 0.1 — 31 décembre 2026

---

## 1. Objet

IFANT est le noyau méthodologique proposé pour organiser la lecture conjointe :
- des signaux nutritionnels observés dans un territoire ;
- de la robustesse des données qui soutiennent ces signaux ;
- de l'incertitude et des vérifications encore nécessaires.

IFANT n'est ni un diagnostic, ni un score individuel, ni une classification officielle de gravité nutritionnelle. Il ne remplace pas les protocoles nationaux, les enquêtes représentatives ou les mécanismes d'alerte humanitaire existants.

## 2. Principe non négociable : deux axes, jamais un score opaque

Le système conserve deux sorties indépendantes :

**A. Indice de robustesse de la preuve (IRE)**  
Évalue si les données disponibles sont suffisamment documentées, adaptées et contrôlables pour soutenir une interprétation.

**B. Signal de vigilance nutritionnelle (SVN)**  
Décrit un niveau ou une évolution d'indicateurs nutritionnels et contextuels définis. Il ne mesure pas la qualité des données.

Une troisième sortie décrit explicitement les limites : couverture, données manquantes, incertitude statistique, discordances et hypothèses.

Aucun calcul ne doit fusionner IRE et SVN en une moyenne unique. Une preuve fragile ne doit pas mécaniquement réduire un signal élevé ; elle doit réduire le degré de confiance dans son interprétation et déclencher une vérification.

## 3. Modèle de données minimal

Chaque observation doit être enregistrée avec les champs suivants, ou marquée comme incomplète :

- observation_id ;
- source_id et source_version ;
- producteur et titre documentaire ;
- date_debut_collecte, date_fin_collecte, date_publication ;
- pays, région, district et géographie_version ;
- population_cible, tranche_age, sexe si pertinent ;
- indicateur_id, définition, unité, numérateur et dénominateur ;
- valeur, intervalle de confiance ou erreur-type si disponible ;
- méthode, plan d'échantillonnage et pondération si applicable ;
- type_de_donnée : observation, estimation_modélisée, projection, proxy ou donnée_administrative ;
- statut de validation et statut de comparabilité ;
- licence, conditions d'accès et restrictions ;
- empreinte du fichier source et historique des transformations.

Les valeurs absentes restent nulles avec un motif documenté. Zéro est une valeur mesurée, jamais un substitut à une donnée absente.

## 4. Calcul de l'IRE — robustesse de la preuve

### 4.1 Dimensions à examiner

Chaque dimension reçoit un état documenté et une justification. Le barème ordinal proposé pour les essais est :
- 0 : non documenté ou non vérifiable ;
- 1 : partiellement documenté, avec limite majeure ;
- 2 : documenté et acceptable pour l'usage défini ;
- NA : non applicable, avec justification.

Dimensions candidates :

| Code | Dimension | Question de contrôle |
|---|---|---|
| P | Provenance | La source primaire, le producteur et la version sont-ils vérifiables ? |
| T | Temporalité | Les dates de collecte et de publication sont-elles connues et adaptées à l'usage ? |
| G | Couverture géographique | Le territoire observé correspond-il au territoire analysé ? |
| R | Représentativité | La population et le plan d'échantillonnage permettent-ils l'inférence annoncée ? |
| M | Méthode | Définition, instrument, protocole et traitement sont-ils documentés ? |
| C | Complétude | Numérateur, dénominateur, unité, période et métadonnées nécessaires sont-ils présents ? |
| H | Harmonisation | L'indicateur est-il comparable aux autres observations utilisées ? |
| V | Vérifiabilité | Les valeurs et transformations peuvent-elles être retracées et contrôlées ? |

Le statut NA est exclu du dénominateur, mais son motif est conservé. Une dimension essentielle non applicable par erreur ne peut pas être neutralisée.

### 4.2 Score descriptif provisoire

Pour un ensemble de dimensions applicables D :

IRE_brut = 100 × somme(s_d) / (2 × nombre_de_dimensions_applicables)

où s_d appartient à {0,1,2}.

Cette valeur est une synthèse descriptive, pas une probabilité de fiabilité. Elle ne doit être affichée que si :
- les dimensions essentielles P, G, M, C et V sont évaluées ;
- au moins 6 dimensions applicables sont renseignées ;
- aucune règle bloquante n'est déclenchée.

Sinon, l'IRE est affiché « non calculable — métadonnées insuffisantes », avec la liste des éléments manquants.

### 4.3 Règles bloquantes

Un score numérique ne doit pas masquer une défaillance critique. Les cas suivants bloquent l'usage inférentiel :
- source primaire inconnue ou impossible à vérifier ;
- population cible indéterminée ;
- définition ou unité inconnue ;
- période de collecte absente lorsque la temporalité est importante ;
- géographie non identifiable ;
- dénominateur absent pour un taux ou une prévalence ;
- licence ou autorisation incompatible avec l'usage envisagé.

La donnée peut rester visible dans le registre comme élément documentaire, mais elle ne contribue pas au calcul d'un signal quantitatif tant que le problème n'est pas résolu.

### 4.4 Fraîcheur temporelle

La fraîcheur ne doit pas reposer sur une durée universelle. Elle est évaluée par rapport à l'indicateur et à l'usage :
- indicateurs de situation aiguë : période récente nécessaire ;
- indicateurs structurels : séries plus espacées potentiellement utiles ;
- données contextuelles : validité dépendante du phénomène et de la saison.

La fonction de décroissance temporelle éventuelle doit être définie par domaine et validée avec les utilisateurs. L'âge d'une donnée ne la rend pas fausse ; il limite son aptitude à décrire la situation actuelle.

## 5. Calcul du SVN — signal de vigilance

### 5.1 Ne pas agréger des indicateurs incompatibles

Chaque indicateur est analysé séparément selon :
- sa définition et son unité ;
- sa population cible ;
- son échelle géographique ;
- sa période de référence ;
- sa méthode de collecte ;
- son sens épidémiologique ou opérationnel.

La prévalence de malnutrition aiguë, un indice de prix et une anomalie pluviométrique ne doivent pas être additionnés directement. Une synthèse multi-indicateurs n'est autorisée qu'avec un modèle explicite, documenté et validé.

### 5.2 Comparaison temporelle

Lorsque des observations comparables existent, le système peut calculer :
- variation absolue et relative ;
- comparaison à une période saisonnière équivalente ;
- écart à une référence historique ;
- tendance et rupture potentielle ;
- intervalle d'incertitude lorsque les données le permettent.

Pour les séries suffisamment longues et adaptées, des méthodes robustes peuvent être testées : médiane et écart absolu médian, régression robuste, cartes de contrôle, CUSUM ou détection de ruptures. Le choix dépend de la structure des données et doit être justifié.

Un score standardisé du type z-score n'est utilisable que si ses hypothèses sont raisonnables et si la référence est pertinente. Il ne doit pas être calculé sur une série trop courte ou non comparable.

### 5.3 Seuils

Aucun seuil universel nouveau n'est inventé par le projet. Les seuils opérationnels doivent provenir :
- des normes et protocoles reconnus applicables ;
- de seuils nationaux officiellement adoptés ;
- ou d'une procédure statistique préspécifiée et validée sur des données indépendantes.

Tout seuil est associé à sa source, sa version, son domaine d'application et sa date de validité.

### 5.4 Catégories de sortie

Les libellés d'interface provisoires sont :
- signal non élevé dans les données évaluables ;
- évolution à surveiller ;
- signal nécessitant une revue ;
- signal prioritaire à vérifier ;
- indéterminé — données insuffisantes.

Ces libellés ne sont pas des niveaux officiels d'urgence. Ils ne seront activés qu'après définition des règles et validation par les responsables compétents.

## 6. Matrice IFANT

| Signal SVN | Robustesse IRE | Sortie |
|---|---|---|
| Élevé | Élevée | Signal étayé ; revue et action selon procédures officielles |
| Élevé | Faible ou bloquée | Signal potentiel ; vérification prioritaire, pas de conclusion catégorique |
| Faible | Élevée | Aucun signal élevé détecté dans les données évaluables ; surveillance continue |
| Faible | Faible ou bloquée | Situation indéterminée ; ne pas conclure à l'absence de risque |
| Non calculable | Quelconque | Afficher la raison et les données requises |

La matrice doit afficher les observations contributrices et contradictoires. Un signal isolé ne doit pas être présenté comme une tendance confirmée.

## 7. Traitement des données hétérogènes

### 7.1 Données observées et estimations modélisées
Elles sont stockées dans des catégories distinctes. Une estimation modélisée ne doit jamais être affichée comme une mesure d'enquête. Les intervalles d'incertitude, hypothèses et versions du modèle sont conservés.

### 7.2 Données administratives
Elles peuvent refléter l'activité des services et la population qui y accède, pas nécessairement la prévalence dans toute la population. Les biais de couverture et les changements de dénominateur doivent être documentés.

### 7.3 Données contextuelles
Prix, climat et sécurité alimentaire sont des facteurs de contexte ou des signaux indirects. Ils ne remplacent pas une mesure nutritionnelle. Toute relation statistique utilisée doit être testée et interprétée sans causalité abusive.

### 7.4 Géographie
Les changements de limites administratives sont documentés. Une conversion entre géographies exige une table de correspondance et une méthode explicite. Aucune précision locale n'est créée à partir de données uniquement nationales.

## 8. Explicabilité obligatoire

Pour chaque résultat, l'interface doit répondre à six questions :
1. Quel signal a été détecté ?
2. Quelles observations y contribuent ?
3. Quelle est la période et la population concernées ?
4. Quelle est la robustesse de la preuve ?
5. Quelles données manquent ou se contredisent ?
6. Quelle vérification est recommandée, et sur quelle règle repose-t-elle ?

Chaque résultat doit porter un identifiant de calcul, la version du code, la version des règles, la date de calcul et les identifiants des sources.

## 9. Protocole de validation

### Validation du contenu
Un panel multidisciplinaire vérifie la pertinence des dimensions IRE, les règles bloquantes et les indicateurs autorisés.

### Fiabilité inter-évaluateurs
Plusieurs évaluateurs notent indépendamment un échantillon de sources. Mesurer l'accord inter-évaluateurs (kappa pondéré ou coefficient adapté au plan), identifier les dimensions ambiguës et réviser le manuel de cotation.

### Validité de construit
Tester si les dimensions IRE décrivent bien la qualité documentaire attendue, sans confondre quantité de données et qualité.

### Validité prédictive ou de détection
Lorsque des événements de référence fiables existent, évaluer les signaux SVN en aveugle et sur des périodes hors échantillon. Rapporter sensibilité, spécificité, valeurs prédictives, délai de détection et taux de fausses alertes avec intervalles de confiance.

### Robustesse
Tester les résultats selon les sources retirées, les valeurs manquantes, les changements de géographie, les hypothèses et les pondérations candidates.

### Validation opérationnelle
Faire examiner les alertes par des utilisateurs cibles. Mesurer la compréhension, le temps de vérification, les décisions induites et les erreurs d'interprétation.

## 10. Tests logiciels minimaux

Le moteur doit comporter des tests automatisés démontrant au minimum :
- une valeur manquante n'est jamais transformée en zéro ;
- une source non traçable est bloquée pour l'inférence ;
- une estimation modélisée reste identifiée comme telle ;
- un dénominateur absent bloque un taux ;
- une donnée hors période n'est pas traitée comme actuelle ;
- des géographies incompatibles ne sont pas agrégées silencieusement ;
- une source dupliquée ne compte pas comme preuve indépendante ;
- une modification de règle crée une nouvelle version de calcul ;
- toute alerte affiche ses sources et sa justification ;
- une erreur de calcul produit « indéterminé » et non un résultat par défaut.

## 11. Décisions à prendre avant codage

Les décisions suivantes nécessitent une revue scientifique :
1. liste initiale d'indicateurs et leurs définitions ;
2. dimensions essentielles de l'IRE selon le type de source ;
3. règles de fraîcheur par domaine ;
4. méthodes de séries temporelles admissibles par indicateur ;
5. références et seuils officiels applicables ;
6. critères de déclenchement d'une revue humaine ;
7. jeux de données d'essai dont l'usage est autorisé.

## 12. Définition de « prêt pour prototype »

Le noyau est prêt pour un prototype lorsque :
- le dictionnaire de données est versionné ;
- les règles de blocage sont implémentées ;
- le calcul IRE est reproductible ;
- le SVN fonctionne au niveau d'un indicateur à la fois ;
- la matrice IFANT sépare les deux axes ;
- les tests logiciels minimaux passent ;
- un rapport explique chaque résultat ;
- les limites sont visibles et aucune alerte n'est présentée comme une décision officielle.

**Position méthodologique :** la priorité est la fiabilité et l'explicabilité. L'intelligence artificielle prédictive ne sera introduite qu'après établissement d'une référence statistique robuste et d'une validation indépendante.
