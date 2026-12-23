# OAIN DATA — Guide d'importation des données agrégées
Version 1.0 — 24 décembre 2026  
Institution : Académie de Recherche en Nutrition Humaine (ARSNH)

## 1. Objet
Ce guide accompagne le fichier `oain-import-template.csv`. Il standardise la préparation des estimations agrégées destinées à l'Observatoire africain d'intelligence nutritionnelle (OAIN DATA). Il ne constitue pas une preuve qu'une donnée a été importée ou validée.

## 2. Unité d'enregistrement
Une ligne représente une estimation agrégée pour un indicateur, une population, un territoire, une période et une source donnés. Ne jamais charger de noms, numéros, coordonnées individuelles ou microdonnées identifiantes dans ce gabarit.

## 3. Champs essentiels
- `iso3` : code pays ISO 3166-1 alpha-3 (ex. NER pour Niger, BFA pour Burkina Faso).
- `indicator_id` : identifiant stable du référentiel OAIN DATA. Ne pas inventer d'identifiant ; faire valider tout nouvel indicateur.
- `dataset_code`, `source_id` : identifiants du jeu de données et de la source dans le catalogue.
- `reference_year` : année de référence de l'estimation ; ne pas confondre avec `publication_year`.
- `geographic_level` : niveau géographique documenté (national, region, district, commune, etc.). Les codes administratifs doivent être traçables.
- `population_group`, âges, sexe et grossesse : préciser la population réellement couverte.
- `estimate_type` : préciser prevalence, mean, count, rate ou autre définition contrôlée.
- `value`, `unit` : valeur et unité. Utiliser un point décimal dans le CSV.
- `numerator`, `denominator` : renseigner lorsque définis et disponibles ; documenter toute absence.
- `standard_error`, `confidence_level`, `ci_lower`, `ci_upper` : incertitude statistique si publiée ou calculée selon une méthode documentée.
- `sampling_weighted` : true/false/unknown selon la méthode de l'estimation.
- `methodology_version` : version normative appliquée.
- `source_url`, `source_title`, `publication_year` : provenance vérifiable.
- `coverage` : couverture géographique et/ou populationnelle précise.
- `quality_status` : statut de travail contrôlé : draft, prechecked, needs_correction, in_review, validated, rejected. Seul validated peut être exposé comme donnée validée.
- `validation_date` : date ISO 8601 après validation formelle uniquement.

## 4. Valeurs manquantes
Ne pas coder une donnée manquante par 0. Utiliser une cellule vide pour une valeur non fournie, et expliquer dans `notes` ou dans les métadonnées si elle est non collectée, non publiée, non applicable ou indisponible. Le zéro est une valeur numérique réelle uniquement lorsqu'il est rapporté comme tel par la source.

## 5. Contrôles préalables
1. Vérifier l'existence de la source et l'accès au document original.
2. Vérifier le code ISO3 et le niveau géographique.
3. Vérifier l'identifiant et la version de l'indicateur.
4. Vérifier la population, les bornes d'âge, le sexe et le statut physiologique.
5. Vérifier l'année, la période de rappel et le champ géographique.
6. Vérifier unité, numérateur, dénominateur et méthode de pondération.
7. Vérifier les bornes logiques, doublons et intervalles de confiance.
8. Vérifier les droits de réutilisation et de diffusion.
9. Faire réaliser la revue scientifique avant tout statut validated.

## 6. Comparabilité
Deux valeurs ne sont comparables que si la définition, la population, la période, la méthode, le dénominateur, la couverture et les traitements statistiques sont suffisamment harmonisés. Pour les indicateurs IYCF, appliquer les définitions OMS/UNICEF 2021 ; pour MDD-W, appliquer le guide FAO 2016. Ne pas mélanger les anciennes définitions 4/7 groupes avec MDD 5/8 groupes.

## 7. Statuts
- draft : préparation initiale.
- prechecked : contrôles techniques effectués.
- needs_correction : anomalies à corriger.
- in_review : en revue méthodologique/scientifique.
- validated : validation documentée par une personne habilitée.
- rejected : non retenu, motif conservé.

## 8. Sécurité et gouvernance
Le dépôt public GitHub Pages ne doit contenir aucune clé secrète, mot de passe, chaîne de connexion ou donnée individuelle. Les données sensibles et microdonnées doivent rester dans un environnement à accès restreint, avec base légale, contrôle d'accès, journalisation et procédure de sauvegarde. La publication publique se limite aux agrégats dont la diffusion est autorisée.

## 9. Sources candidates pour le lot Niger
Examiner les sources primaires et leurs métadonnées avant extraction : Institut National de la Statistique du Niger, enquêtes DHS, MICS/UNICEF, OMS/UNICEF JME, FAO. Une source candidate ne doit jamais être présentée comme déjà intégrée.

## 10. État initial connu
À la suite du contrôle communiqué sur la base OAIN DATA le 23 décembre 2026 : 54 pays référencés, 10 sources répertoriées, 8 indicateurs répertoriés, aucune observation validée, aucun jeu de données validé et une importation initialisée mais non finalisée. Ces éléments décrivent l'état du catalogue au moment du contrôle, pas la couverture statistique réelle du continent.
