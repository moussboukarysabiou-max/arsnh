# ARSNH — Plan d'analyse statistique préspécifié (SAP) — version de travail

**Version :** 0.1 — 28 décembre 2026  
**Projet :** saisonnalité, alimentation, expositions entériques, microbiome intestinal et croissance linéaire  
**Statut :** cadre préparatoire ; à finaliser après revue systématique, choix du critère principal, faisabilité et calcul d'effectif.  
**Référence conceptuelle :** DAG ARSNH v1.0.

> Ce document ne fixe aucun effectif, effet attendu, seuil de significativité spécifique ni résultat. Les décisions finales doivent être arrêtées avant l'accès aux données de résultats et consignées dans une version horodatée du protocole.

## 1. Principes d'analyse

1. Distinguer les analyses confirmatoires, secondaires et exploratoires.
2. Définir un seul critère principal et une seule exposition principale avant le recrutement.
3. Respecter l'ordre temporel : exposition mesurée avant la période de croissance analysée.
4. Construire l'ensemble d'ajustement à partir du DAG et des connaissances scientifiques, jamais par sélection automatique de variables selon les p-values univariées.
5. Rapporter les estimations, intervalles de confiance, dénominateurs et données manquantes ; ne pas interpréter la seule p-value.
6. Séparer association prospective, médiation et modification d'effet.
7. Documenter le pipeline analytique, les versions logicielles, les transformations, les exclusions et les écarts au SAP.

## 2. Population d'analyse

### Population cible
Enfants suivis dans les sites retenus, avec âge exact documenté et fenêtre d'observation définie dans le protocole final.

### Populations analytiques à distinguer
- **Cohorte recrutée :** tous les enfants inclus après consentement.
- **Cohorte de suivi :** enfants disposant d'au moins une mesure anthropométrique de suivi.
- **Population microbiome :** enfants avec échantillon conforme aux critères qualité préspécifiés.
- **Population d'analyse principale :** enfants répondant aux critères du critère principal et de l'exposition principale, selon une stratégie de données manquantes préétablie.

Ne pas exclure silencieusement les enfants sans échantillon microbiome : comparer leurs caractéristiques aux enfants analysés afin d'évaluer un biais de sélection potentiel.

## 3. Critère principal — décision encore ouverte

Deux options sont recevables, mais elles ne doivent pas être déclarées co-primaires sans justification de puissance :

**Option A — changement de LAZ/HAZ entre deux temps préspécifiés.**  
Avantage : interprétation simple. Limite : dépend de la qualité des deux mesures et ne décrit pas toute la trajectoire.

**Option B — vitesse de croissance linéaire sur un intervalle préspécifié.**  
Avantage : exploite le temps entre mesures. Limite : sensible à l'erreur de mesure, aux intervalles inégaux et aux mesures extrêmes.

La mesure primaire doit être choisie après examen de la fréquence des visites, de la qualité anthropométrique attendue et des objectifs cliniques. LAZ/HAZ doit être calculé avec le standard de croissance OMS approprié, l'âge et le sexe exacts, avec procédures de contrôle des mesures.

Le retard de croissance binaire (seuil OMS) sera secondaire, car la dichotomisation perd de l'information et peut réduire la puissance.

## 4. Exposition microbiome — hiérarchie à préspécifier

Ne pas choisir après coup le taxon ou la voie qui produit le résultat le plus significatif.

Ordre de décision proposé :
1. **Exposition primaire fonctionnelle**, si la méthode et l'hypothèse biologique sont suffisamment justifiées et si la mesure est réellement disponible (fonction/potentiel métagénomique ou métabolite mesuré, clairement distingués).
2. **Exposition primaire taxonomique**, si aucune mesure fonctionnelle fiable n'est réalisable ; définir à l'avance l'indice ou le groupe taxonomique.
3. Les autres taxons, voies et indices sont exploratoires, avec contrôle de la multiplicité.

Le choix final doit préciser : plateforme, région ciblée, pipeline, unité d'analyse, normalisation, profondeur minimale, filtres de prévalence, traitement des zéros, contrôle des contaminants, lots, témoins, critères de qualité et version des bases de référence.

## 5. Estimand principal

Association prospective entre l'exposition microbiome à T et la croissance linéaire sur l'intervalle T→T+1, conditionnellement aux causes communes antérieures mesurées et justifiées par le DAG.

L'estimand doit préciser :
- unité de contraste de l'exposition (par écart-type, quantile défini ou contraste biologiquement interprétable) ;
- unité de l'outcome (variation de LAZ ou vitesse de croissance) ;
- fenêtre temporelle ;
- population concernée ;
- effet total ou direct visé ;
- traitement des événements intercurrents (infection aiguë, antibiothérapie, perte de suivi).

Le terme « effet causal » ne sera utilisé que si les hypothèses d'identification sont explicitement défendables.

## 6. Modèle principal candidat

Pour un outcome continu répété, un modèle longitudinal à effets mixtes peut être envisagé, avec :
- intercept aléatoire individuel ;
- structure temporelle adaptée au nombre et à l'espacement des visites ;
- effet du site si plusieurs sites sont inclus (fixe ou aléatoire selon le nombre et le plan d'échantillonnage) ;
- exposition microbiome mesurée avant l'intervalle de croissance ;
- ensemble d'ajustement préspécifié selon le DAG.

La forme exacte (linéaire, spline, interactions temps-exposition) sera choisie en fonction de la distribution, du calendrier et des hypothèses. Vérifier résidus, non-linéarité, influence, convergence et sensibilité aux choix de structure.

Pour une mesure unique de changement de LAZ, une régression linéaire ajustée sur LAZ initial peut être plus interprétable qu'une simple comparaison de changements non ajustée ; le choix doit être préspécifié et cohérent avec l'estimand.

## 7. Covariables et temporalité

Le noyau d'ajustement potentiel comprend, selon le DAG final et la disponibilité :
- âge exact au temps pertinent et sexe ;
- site et période calendaire ;
- niveau socio-économique et éducation maternelle ;
- taille à la naissance ou indicateur fiable de croissance initiale ;
- LAZ antérieur ;
- alimentation/allaitement antérieurs ;
- expositions entériques antérieures ;
- antibiotiques, antiparasitaires et autres traitements antérieurs ;
- facteurs WASH pertinents.

Ne pas ajuster automatiquement sur :
- inflammation mesurée après l'exposition microbiome si l'estimand est total ;
- variables conséquences de l'exposition ;
- médiateurs ;
- colliders possibles ;
- variables sélectionnées uniquement parce que p<0,20 en analyse bivariée.

Le jeu final doit être réduit, justifié et temporellement ordonné. Les confondants dépendants du temps affectés par des expositions antérieures peuvent nécessiter une g-formule ou des modèles structurels marginaux ; ces méthodes ne seront utilisées que si les données, l'effectif et les hypothèses le permettent.

## 8. Analyses secondaires

- association alimentation/allaitement → microbiome ;
- association saison et contexte climatique → alimentation, expositions entériques et microbiome ;
- association expositions entériques → microbiome et croissance ;
- inflammation comme outcome ou médiateur potentiel ;
- trajectoires de LAZ ;
- retard de croissance binaire en analyse secondaire ;
- analyses stratifiées préspécifiées selon saison ou allaitement, si puissance suffisante.

## 9. Microbiome : exigences analytiques

Les données de microbiome sont souvent compositionnelles, fortement dimensionnelles et sensibles aux lots. Le pipeline doit :
- examiner profondeur, couverture, contaminants et contrôles négatifs/positifs ;
- rapporter la prévalence et la distribution des caractéristiques ;
- choisir des méthodes compatibles avec les données compositionnelles et la question ;
- ne pas interpréter l'abondance relative comme abondance absolue ;
- traiter les zéros selon une méthode justifiée ;
- contrôler les effets de lot et les différences de laboratoire ;
- corriger la multiplicité (par exemple contrôle du taux de fausses découvertes) pour les analyses à grande dimension ;
- distinguer analyse taxonomique, fonction prédite, potentiel fonctionnel mesuré, expression et métabolites.

Une analyse 16S avec fonctions inférées ne doit pas être présentée comme une métagénomique fonctionnelle. Les analyses omiques exploratoires doivent être clairement étiquetées.

## 10. Médiation et interaction

### Médiation
Aucune analyse de médiation ne sera considérée confirmatoire sans :
- ordre temporel exposition → médiateur → outcome ;
- hypothèses explicites sur la confusion ;
- mesure suffisante des facteurs de confusion ;
- méthode adaptée aux confondants médiateur–outcome affectés par l'exposition ;
- analyse de sensibilité aux confusions non mesurées.

Les effets indirects et directs ne seront pas calculés par simple multiplication de coefficients sans justification.

### Interaction
Limiter les interactions confirmatoires à celles qui ont une justification préalable (par exemple saison ou allaitement). Définir l'échelle d'interaction et rapporter les estimations avec intervalles de confiance. Les analyses d'interaction multiples seront exploratoires.

## 11. Données manquantes et pertes de suivi

- Décrire la proportion et les motifs de données manquantes par variable, visite et groupe.
- Comparer les profils des participants suivis et perdus de vue.
- Ne pas coder une donnée non mesurée comme zéro.
- Définir les critères d'exclusion d'échantillons biologiques avant l'analyse.
- Envisager l'imputation multiple si les hypothèses sont plausibles et si le modèle d'imputation respecte la structure longitudinale.
- Envisager pondération par probabilité inverse de suivi si la perte de suivi dépend de facteurs observés et si les poids sont estimables.
- Réaliser des analyses de sensibilité aux mécanismes de données manquantes non aléatoires lorsque pertinent.

## 12. Multiplicité, sous-groupes et analyses exploratoires

- Définir une famille d'hypothèses confirmatoires limitée.
- Appliquer une correction adaptée (par exemple Benjamini–Hochberg pour familles d'analyses omiques exploratoires), en rapportant p-values brutes et ajustées.
- Préspécifier les sous-groupes ; éviter les découpages post hoc.
- Distinguer résultats confirmatoires, secondaires et générateurs d'hypothèses.
- Répliquer les signaux majeurs dans un échantillon indépendant si possible.

## 13. Calcul d'effectif et précision

Aucun effectif n'est proposé à ce stade. Le calcul dépendra :
- de l'outcome primaire choisi ;
- de l'exposition microbienne principale et de sa distribution ;
- de la corrélation intra-individuelle ;
- du nombre et de l'espacement des mesures ;
- du regroupement par site ;
- de la perte de suivi anticipée ;
- de la proportion d'échantillons biologiques non conformes ;
- de la multiplicité si l'exposition est omique.

Privilégier des simulations adaptées au modèle longitudinal final plutôt qu'une formule simplifiée non alignée sur le plan d'analyse. Documenter toutes les hypothèses et effectuer une analyse de sensibilité.

## 14. Analyses de sensibilité minimales

1. Exclusion ou stratification des prélèvements proches d'une antibiothérapie, selon une fenêtre préspécifiée.
2. Exclusion des épisodes d'infection aiguë au prélèvement, si justifiée.
3. Ajustement alternatif sur alimentation et allaitement antérieurs.
4. Modèles alternatifs pour le temps et la structure de corrélation.
5. Traitement alternatif des valeurs extrêmes et des échantillons de faible qualité.
6. Comparaison des résultats avec et sans pondération de perte de suivi.
7. Analyse des participants avec mesures répétées complètes versus méthodes utilisant les données disponibles.
8. Sensibilité aux choix de transformation et de normalisation microbiome.

## 15. Transparence et reproductibilité

- Versionner le protocole, le SAP, le dictionnaire de données et les scripts.
- Utiliser un dépôt avec historique des modifications et accès contrôlé aux données sensibles.
- Conserver un journal d'exclusion et de nettoyage.
- Documenter les versions de R/Python et des packages.
- Publier les scripts et données non identifiantes lorsque les autorisations et consentements le permettent.
- Déclarer les écarts au SAP et dater toute modification.
- Ne jamais fabriquer ni compléter les résultats manquants.

## 16. Décisions encore requises

Avant de transformer ce cadre en SAP final :
1. confirmer le pays et les sites d'étude avec partenaires réels ;
2. choisir le critère principal ;
3. choisir l'exposition microbienne principale ;
4. définir les temps et la fréquence de suivi ;
5. sélectionner la méthode de laboratoire et les contrôles qualité ;
6. finaliser le DAG avec les co-investigateurs ;
7. estimer les paramètres à partir de la revue et du pilote ;
8. réaliser le calcul d'effectif par simulation ;
9. obtenir les autorisations éthiques et réglementaires ;
10. verrouiller le SAP avant l'analyse des outcomes.

**Décision actuelle :** cadre d'analyse préparatoire. Le projet reste en phase de revue et de conception ; aucune cohorte ne doit être lancée sur la base de ce document seul.
