# ARSNH — Guide d'extraction des résultats par estimation (niveau résultat)

**Version :** 1.0 — 28 décembre 2026  
**Fichier associé :** `ARSNH-resultats-estimations-microbiome-croissance.csv`  
**Dépendance :** la ligne « rapport » de la grille principale identifie la publication ; ce fichier identifie chaque estimation statistique distincte.

## 1. Pourquoi une grille séparée est nécessaire

Une publication peut rapporter plusieurs outcomes, taxons, voies fonctionnelles, temps de suivi, modèles ajustés et analyses de sensibilité. Une seule ligne par article ne peut pas représenter correctement toutes ces estimations. La grille principale conserve les caractéristiques du rapport ; le présent registre utilise **une ligne par estimation exploitable**.

Exemples de lignes distinctes :
- LAZ à 12 mois et LAZ à 18 mois ;
- association taxon A–LAZ et voie fonctionnelle B–vitesse de croissance ;
- modèle brut et modèle ajusté principal (identifier clairement le modèle retenu) ;
- saison des pluies versus saison sèche, si estimations distinctes ;
- sous-groupe 6–23 mois séparé de la population totale.

Ne pas créer une ligne par p-value isolée sans estimateur, définition de l'exposition et outcome.

## 2. Identifiants et liens

- `result_id` : identifiant unique, par exemple RES001.
- `report_id` : identifiant du rapport dans la grille principale.
- `study_id` et `cohort_parent_id` : reprendre exactement les identifiants de la grille principale.
- Une publication secondaire issue de la même cohorte conserve son propre `report_id`, mais partage le `cohort_parent_id`.

## 3. Règles d'extraction

1. Relever d'abord l'estimation du modèle principal préspécifié par les auteurs ; si ce statut est impossible à établir, coder le choix comme incertain dans `notes`.
2. Extraire l'estimation et l'intervalle de confiance tels que publiés, sans recalcul silencieux.
3. Conserver l'échelle : β standardisé ou non standardisé, unité de LAZ, log-transformation, ratio, différence, etc. Préciser dans `model_scale`.
4. Distinguer modèle brut et modèle ajusté. Ne pas choisir le modèle qui donne le résultat le plus significatif.
5. Pour les analyses multiples, enregistrer la méthode de correction de multiplicité et le résultat corrigé lorsqu'il est disponible.
6. Définir précisément le temps : âge à la mesure, intervalle entre prélèvement microbiome et mesure de croissance, ou période de suivi.
7. Coder la temporalité : `microbiome_before_growth`, `concurrent`, `growth_before_microbiome`, `unclear`.
8. Pour la saison, extraire la définition donnée par les auteurs ; ne pas inférer à partir du mois seul.
9. Pour les âges mixtes, indiquer si l'estimation 6–23 mois est séparée. Si non, l'estimation ne répond pas directement à la population cible.
10. Citer la page, le tableau, la figure ou le supplément dans `table_figure_page` et conserver un extrait court exact dans `verbatim_support`.

## 4. Codage des données absentes

- `NR` : information non rapportée après examen de la source.
- `NA` : champ non applicable.
- `unclear` : information présente mais ambiguë.
- Cellule vide : extraction pas encore effectuée ; ne pas confondre avec NR.

## 5. Interprétation statistique

- Une p-value ne constitue pas une mesure de l'importance de l'association.
- Une association statistiquement significative ne prouve ni causalité ni mécanisme.
- Un résultat non significatif ne prouve pas l'absence d'association ; examiner l'estimation, l'intervalle de confiance et la précision.
- Les résultats taxonomiques, fonctions prédites à partir du 16S, potentiel métagénomique, activité métatranscriptomique et métabolites mesurés doivent rester séparés.
- Les estimations issues de participants qui se chevauchent ne doivent pas être considérées comme indépendantes dans une méta-analyse.
- Ne pas combiner les outcomes LAZ/HAZ, changement de LAZ/HAZ, vitesse de croissance et retard de croissance binaire sans justification et méthode appropriées.

## 6. Contrôle à deux évaluateurs

Chaque résultat doit être extrait indépendamment par deux évaluateurs, puis comparé. Les divergences sont conservées et arbitrées. Une extraction n'est validée que lorsque la source primaire, le dénominateur, le temps, l'outcome, l'estimation, l'intervalle de confiance et le modèle sont vérifiés.

## 7. Statut actuel

Ce fichier est un modèle vide à remplir à partir des articles et suppléments accessibles. Il ne contient aucune estimation de résultat et ne doit pas être interprété comme une base de données déjà extraite.
