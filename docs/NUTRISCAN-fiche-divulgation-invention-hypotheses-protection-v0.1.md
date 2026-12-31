# NUTRISCAN AFRICA — Fiche de divulgation technique et hypothèses de protection v0.1

**Date de rédaction :** 31 décembre 2026  
**Statut :** document de travail confidentiel à faire examiner  
**Projet :** NUTRISCAN AFRICA  
**Structure porteuse envisagée :** ARSNH  
**Infrastructure de données envisagée :** OAIN DATA  
**Avertissement :** ce document ne constitue ni un avis juridique, ni une recherche d'antériorité achevée, ni une conclusion de brevetabilité. Les auteurs, inventeurs, titulaires et contributions doivent être confirmés par les personnes concernées.

## 1. Objet de la divulgation

Décrire une architecture logicielle d'aide à l'analyse de données nutritionnelles territoriales hétérogènes, conçue pour :
- évaluer la traçabilité et la complétude documentaire des preuves ;
- détecter les incompatibilités de définition, de population, de période, d'unité et de géographie ;
- analyser séparément les signaux statistiques observés ;
- orienter les signaux vers une vérification proportionnée à la qualité des preuves ;
- conserver un historique explicable des données, règles, résultats et décisions humaines.

Le problème visé n'est pas simplement l'absence de tableaux de bord. Il concerne le risque de produire des comparaisons ou alertes trompeuses lorsque les données sont incomplètes, anciennes, non comparables, insuffisamment documentées ou issues de sources de nature différente.

## 2. Problème technique et opérationnel

Dans les contextes où les données nutritionnelles proviennent de sources multiples, les systèmes d'analyse peuvent rencontrer :
1. des métadonnées manquantes ou non normalisées ;
2. des définitions d'indicateurs différentes malgré des libellés proches ;
3. des dénominateurs, populations cibles ou méthodes d'échantillonnage incompatibles ;
4. des écarts de résolution géographique ;
5. des périodes de collecte non synchronisées ;
6. des observations, estimations modélisées et données administratives mélangées ;
7. des valeurs atypiques qui peuvent résulter d'une erreur, d'un changement réel ou d'une différence méthodologique ;
8. des alertes difficiles à retracer jusqu'aux documents sources et aux règles qui les ont produites.

Le risque est qu'un signal statistique soit interprété comme une situation nutritionnelle confirmée alors que sa base documentaire est faible.

## 3. Solution technique proposée

Le système organise le traitement en étapes traçables :

### Étape A — Ingestion et identification
- Import de fichiers structurés ou saisie contrôlée.
- Attribution d'un identifiant stable à chaque source, jeu de données et observation.
- Conservation de l'origine, de la date d'import et de la version.
- Distinction entre données observées, administratives, estimées, imputées et contextuelles.

### Étape B — Profil documentaire de la preuve
Chaque source ou observation reçoit un profil de métadonnées comprenant, selon le cas :
- provenance et document justificatif ;
- date ou période de collecte ;
- territoire et niveau géographique ;
- population cible et représentativité ;
- définition et version de l'indicateur ;
- unité, numérateur et dénominateur ;
- méthode, plan d'échantillonnage et taille d'échantillon ;
- complétude et possibilité de vérification.

Les dimensions non applicables sont distinguées des dimensions inconnues. Une donnée absente n'est jamais convertie silencieusement en zéro.

### Étape C — Calcul IRE
L'Indice de robustesse de la preuve (IRE) synthétise les dimensions documentaires renseignées selon une règle versionnée. Il est accompagné :
- de la liste des dimensions évaluées ;
- des éléments manquants ;
- des motifs de blocage ;
- de la date et de la version de la règle ;
- d'un statut explicite : calculable, provisoire ou indéterminé.

L'IRE mesure la robustesse documentaire et la traçabilité, non la véracité intrinsèque de l'observation.

### Étape D — Contrôle de comparabilité
Avant agrégation ou comparaison, le système confronte les métadonnées essentielles :
- définition d'indicateur ;
- population cible ;
- tranche d'âge et sexe, le cas échéant ;
- période ;
- unité et dénominateur ;
- méthode ;
- territoire et résolution géographique ;
- statut observé ou estimé.

Le moteur peut autoriser, avertir ou bloquer une opération selon des règles explicites et versionnées. Un blocage doit fournir un motif exploitable et ne doit pas être contourné silencieusement.

### Étape E — Analyse SVN
Le Signal de vigilance nutritionnelle (SVN) est calculé indépendamment de l'IRE. Les méthodes possibles dépendent de la structure des données : statistiques robustes, médiane et écart absolu médian, cartes de contrôle, régression robuste ou détection de rupture. Chaque méthode doit déclarer ses prérequis, sa fenêtre temporelle, ses paramètres et ses limites.

Un résultat indéterminé est autorisé lorsque les observations sont trop peu nombreuses, les données trop lacunaires ou la dispersion impropre au calcul.

### Étape F — Matrice de décision et vérification
Les deux axes sont restitués séparément :
- signal élevé / preuve robuste : examen prioritaire et interprétation selon le protocole ;
- signal élevé / preuve fragile : vérification de la source et des données avant toute conclusion ;
- signal faible / preuve robuste : absence de signal détecté dans les limites de la méthode, sans conclure à l'absence de risque ;
- signal faible / preuve fragile : surveillance de la qualité et collecte complémentaire si nécessaire.

Le système ne transforme pas automatiquement un résultat expérimental en alerte officielle. Les décisions institutionnelles restent humaines et suivent les protocoles applicables.

### Étape G — Journal d'audit et reproductibilité
Pour chaque résultat, enregistrer :
- identifiants et versions des sources ;
- métadonnées utilisées ;
- contrôles et anomalies ;
- règles et paramètres appliqués ;
- version du moteur ;
- résultat et incertitude ;
- interventions et validations humaines ;
- horodatage et motif des changements.

## 4. Contribution potentielle et limites

### Contribution à tester
La contribution potentielle est l'enchaînement contrôlé entre profil documentaire, vérification de comparabilité, analyse indépendante du signal et orientation de la vérification, avec blocage explicable des opérations non admissibles et traçabilité des versions.

### Éléments connus qui ne suffisent pas à eux seuls
- tableau de bord, carte ou visualisation ;
- collecte hors ligne ;
- import CSV ou Excel ;
- score générique de qualité des données ;
- détection d'anomalies ;
- alerte sur seuil ;
- fusion de données multi-sources ;
- usage de l'intelligence artificielle.

La recherche d'antériorité doit vérifier si l'enchaînement précis et ses mécanismes sont déjà décrits ou mis en œuvre.

## 5. Hypothèses de revendications techniques candidates

Ces formulations sont des pistes de rédaction pour un conseil en propriété industrielle. Elles ne sont pas des revendications juridiques finalisées et leur nouveauté n'est pas établie.

### Hypothèse 1 — Procédé de qualification et d'analyse
Procédé mis en œuvre par ordinateur pour traiter des données nutritionnelles territoriales provenant de sources hétérogènes, comprenant :
a) l'identification de métadonnées relatives à la provenance, la période, la géographie, la population, la définition de l'indicateur et la méthode ;
b) l'évaluation d'un indice de robustesse documentaire à partir de dimensions distinctes ;
c) le contrôle de compatibilité de ces métadonnées avant une opération de comparaison ou d'agrégation ;
d) le calcul indépendant d'un signal statistique de vigilance ;
e) la production d'un état de traitement combinant séparément le résultat documentaire et le signal statistique ;
f) l'orientation vers une vérification lorsque le signal est présent et que les preuves ne satisfont pas aux critères de robustesse définis ;
g) l'enregistrement des données, règles, paramètres et versions ayant conduit au résultat.

### Hypothèse 2 — Moteur de blocage explicable
Système informatique dans lequel une opération d'agrégation ou de comparaison est refusée ou mise en attente lorsque des métadonnées critiques sont absentes ou incompatibles, le système restituant les dimensions responsables du refus et conservant une trace de la décision.

### Hypothèse 3 — Matrice de vérification à deux axes
Système informatique dans lequel un score de robustesse documentaire et un signal statistique sont calculés indépendamment, puis utilisés pour déterminer un parcours de vérification sans fusionner les deux valeurs dans un score opaque.

### Hypothèse 4 — Reproductibilité versionnée
Système conservant, pour chaque résultat, les versions des jeux de données, métadonnées, règles, paramètres et moteur, afin de reproduire ou expliquer le résultat après modification d'une source ou d'une règle.

**Point de vigilance :** chacune de ces hypothèses peut être couverte en tout ou partie par des antériorités. Une revendication doit porter sur des caractéristiques techniques précises, pas sur le seul objectif métier.

## 6. Effets techniques à démontrer

Les bénéfices ne doivent pas être affirmés sans expérimentation. Les essais devront déterminer si le procédé :
- réduit les comparaisons entre indicateurs incompatibles ;
- empêche la transformation des valeurs manquantes en zéros ;
- identifie les sources non traçables ;
- améliore la reproductibilité des analyses ;
- réduit les fausses alertes par rapport à une analyse sans contrôle documentaire ;
- diminue le temps nécessaire à l'identification des données à vérifier ;
- permet de retrouver chaque résultat depuis ses données sources et ses règles.

## 7. Protocole expérimental minimal

Construire un jeu d'essai documenté avec des cas positifs, négatifs et limites :
1. source sans provenance ;
2. période manquante ou hors fenêtre ;
3. indicateur de même nom mais définition différente ;
4. populations cibles incompatibles ;
5. dénominateur absent ;
6. unité différente ;
7. niveaux géographiques non équivalents ;
8. données observées mélangées à des estimations sans étiquetage ;
9. doublon de source présenté comme preuve indépendante ;
10. série temporelle trop courte ;
11. dispersion nulle pour une méthode fondée sur MAD ;
12. anomalie statistique réelle avec métadonnées robustes ;
13. anomalie apparente issue d'une erreur de saisie ;
14. correction d'une source après analyse ;
15. changement de version de règle.

Comparer le système à une procédure de référence réalisée par des évaluateurs indépendants. Rapporter les erreurs, les faux positifs, les faux négatifs, les blocages corrects, les blocages injustifiés, le temps de revue et l'accord inter-évaluateurs.

## 8. Éléments de preuve à constituer

- Historique daté des versions du code et des spécifications.
- Identité et contribution effective de chaque auteur/inventeur.
- Schémas d'architecture et flux de traitement.
- Exemples synthétiques et jeux de tests reproductibles.
- Résultats d'essais et protocoles.
- Comptes rendus de revue scientifique.
- Liste des composants open source et de leurs licences.
- Contrats, cessions ou accords de contribution si plusieurs personnes interviennent.
- Registre des divulgations publiques, présentations, dépôts et communications.
- Recherche d'antériorité documentée et avis de spécialiste.

## 9. Questions de titularité à résoudre avant tout dépôt

1. Qui a conçu chaque caractéristique technique ?
2. Qui a écrit le code et sous quelles conditions ?
3. L'ARSNH est-elle porteuse, propriétaire ou seulement structure d'accompagnement ?
4. OAIN DATA fournit-elle une infrastructure, une base de données ou des composants réutilisés ?
5. Des collaborateurs, étudiants, salariés ou prestataires ont-ils contribué ?
6. Quelles licences s'appliquent aux composants et données intégrés ?
7. Quels accords écrits encadrent les contributions et la titularité ?

Ne pas attribuer automatiquement la qualité d'inventeur ou la propriété à une structure sans examiner les contributions, contrats et règles applicables.

## 10. Confidentialité et divulgation

Avant publication d'éléments techniques détaillés :
- identifier les informations potentiellement sensibles ;
- établir la liste des personnes ayant accès ;
- vérifier les conditions de confidentialité ;
- examiner l'impact de toute publication antérieure sur la nouveauté dans les pays ciblés ;
- consulter un conseil en propriété industrielle sur le calendrier de dépôt.

La publication d'un dépôt GitHub public peut constituer une divulgation accessible au public. Le présent document doit donc être traité comme une fiche de préparation, et non comme une garantie de protection.

## 11. Décisions recommandées

1. Conserver les versions de conception déjà produites comme historique du projet.
2. Ne pas revendiquer de brevetabilité avant recherche d'antériorité et avis spécialisé.
3. Ne pas divulguer de nouveaux détails sensibles avant décision de stratégie IP.
4. Réaliser une recherche brevets et publications, avec analyse des revendications et familles pertinentes.
5. Faire examiner la titularité et les licences.
6. Réaliser des tests comparatifs indépendants.
7. Déterminer ensuite s'il est préférable de protéger par brevet, droit d'auteur, marque, secret des affaires ou combinaison de ces mécanismes.

## 12. État de maturité

| Domaine | État actuel |
|---|---|
| Concept et architecture | Documentés en version préliminaire |
| Spécification IRE/SVN | Documentée en version préliminaire |
| Prototype HTML local | Réalisé |
| Tests JavaScript simulés | Réalisés, non équivalents à des tests navigateur réels |
| Validation scientifique indépendante | Non réalisée |
| Recherche exhaustive de brevets | Non réalisée |
| Recherche exhaustive de littérature | Non réalisée |
| Liberté d'exploitation | Non évaluée |
| Brevetabilité | Non évaluée |
| Titularité juridique | À confirmer |
| Stratégie de dépôt | À établir avec un spécialiste |

**Conclusion :** NUTRISCAN AFRICA possède une hypothèse de contribution technique structurée et testable. La priorité est maintenant de confronter cette hypothèse aux antériorités et de mesurer ses effets techniques. Aucune garantie de nouveauté, de brevet ou d'exclusivité ne peut être formulée à ce stade.
