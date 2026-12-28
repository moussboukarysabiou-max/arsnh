# ARSNH — Dictionnaire de données de la grille d'extraction

**Version :** 1.0  
**Date :** 28 décembre 2026  
**Fichier associé :** `ARSNH-grille-extraction-etudes-microbiome-croissance.csv`

## Objet

Standardiser l'extraction des études humaines sur microbiome intestinal, alimentation, saisonnalité, expositions entériques et croissance infantile en Afrique. Une ligne représente un rapport/article. Plusieurs rapports issus d'une même cohorte conservent des `report_id` distincts et partagent un `cohort_parent_id`.

## Règles générales

- Ne jamais déduire une valeur absente : coder `NR` (non rapporté), `NA` (non applicable) ou laisser vide selon la règle du champ.
- Les nombres sont stockés sans unité dans la cellule ; l'unité est indiquée dans le nom du champ ou dans les notes.
- Conserver les valeurs exactes de l'article dans `extraction_notes` si la normalisation nécessite une interprétation.
- Ne pas fusionner plusieurs temps de mesure ou plusieurs estimations dans une seule cellule ; créer une ligne par rapport et documenter les résultats multiples dans une table de résultats liée si l'extraction est étendue.
- Les articles de protocole ne sont pas des résultats d'étude : coder `publication_type=protocol` et ne pas renseigner des résultats anticipés comme résultats observés.
- Les résultats 6–23 mois doivent être séparables pour être considérés comme preuve directe de la tranche cible.
- `study_id` identifie l'étude/cohorte ; `report_id` identifie le rapport ; les publications multiples ne sont jamais comptées comme participants indépendants.

## Champs et codage

### Identification et provenance
- `study_id` : identifiant stable de l'étude/cohorte (ex. STUDY001).
- `report_id` : identifiant stable du rapport (ex. REPORT001).
- `doi`, `pmid`, `first_author`, `publication_year`, `title` : métadonnées bibliographiques exactes.
- `publication_type` : article_original, protocole, analyse_secondaire, essai, preprint, résumé_congrès, revue, autre.
- `peer_reviewed` : yes/no/unclear.

### Géographie, contexte et période
- `country`, `country_iso3` : pays et code ISO alpha-3.
- `site` : district, région ou centre selon l'article.
- `setting` : rural/urban/peri-urban/mixed/NR.
- `sahel_west_africa` : Sahel/West_Africa/Other_Africa/Outside_Africa/unclear.
- `season_sampling` : saison explicitement définie par l'étude ; ne pas déduire la saison à partir du mois sans source météorologique.
- `sampling_start`, `sampling_end` : dates ou mois/années tels que rapportés.

### Cohorte et dessin
- `cohort_parent_id` : identifiant commun aux publications issues de la même cohorte.
- `study_design` : cohort_prospective/cohort_retrospective/cross_sectional/RCT/nonrandomized_intervention/case_control/nested_case_control/other.
- `recruitment_method`, `baseline_n`, `analysis_n` : recrutement et effectifs distincts.
- `age_min_months`, `age_max_months` : bornes en mois, conversions documentées.
- `age_6_23_extractable` : yes/no/unclear.
- `sex_distribution` : valeurs rapportées.
- `followup_months`, `sampling_frequency`, `loss_to_followup_pct` : suivi et attrition.

### Microbiome et laboratoire
- `microbiome_domain` : taxonomic/function/metabolomic/culture/multi-omics.
- `microbiome_method` : 16S/shotgun_metagenomics/metatranscriptomics/metabolomics/culture/qPCR/other.
- `16s_region`, `sequencing_platform`, `bioinformatics_pipeline`, `taxonomic_resolution` : méthode exacte.
- `functional_measurement_type` : inferred_from_16S/metagenomic_potential/transcriptomic_activity/metabolite_measured/other.
- `metabolites_measured` : nom, matrice et méthode analytique.
- `stool_storage_protocol`, `contamination_controls`, `data_repository_accession` : qualité pré-analytique et traçabilité.

### Croissance et anthropométrie
- `growth_outcome` : LAZ/HAZ/ΔLAZ/linear_growth_velocity/stunting/WAZ/WHZ/other.
- `growth_reference_standard` : OMS 2006 ou autre référence citée.
- `laz_haz_measured` : yes/no.
- `laz_haz_timepoints` : âges ou temps exacts.
- `linear_growth_velocity` : définition et unité.
- `stunting_definition` : seuil et référence exacte ; ne pas supposer la définition.
- `anthropometry_quality_control` : formation, répétition, calibration, standardisation.

### Expositions et co-expositions
- `diet_assessment_method` : 24h_recall/FFQ/food_record/observation/other.
- `diet_timepoints`, `breastfeeding_measure`, `dietary_diversity_measure` : instrument, période et définition.
- `season_measure` : saison sèche/pluvieuse, pluviométrie ou autre mesure effectivement utilisée.
- `enteropathogen_measure` : panel, méthode, charge, infection symptomatique ou détection asymptomatique.
- `gut_inflammation_biomarkers` : biomarqueur, matrice et méthode.

### Résultats et analyses
- `primary_exposure`, `primary_comparator` : définition opérationnelle.
- `effect_measure` : β, différence moyenne, RR, OR, HR, corrélation ou autre.
- `effect_estimate`, `ci_lower`, `ci_upper`, `p_value` : chiffres exacts et échelle du modèle.
- `adjusted_model`, `confounders_adjusted` : spécification et variables ajustées.
- `missing_data_method`, `multiple_testing_method`, `sensitivity_analysis`, `external_validation` : méthodes et résultats rapportés.

### Qualité, transparence et synthèse
- `risk_of_bias_tool` : outil approprié au dessin (RoB 2, ROBINS-I, QUIPS, JBI ou Newcastle–Ottawa si justifié).
- `risk_of_bias_domains` : jugement domaine par domaine ; éviter un score global non justifié.
- `funding`, `conflicts_of_interest`, `protocol_available`, `code_available`, `data_available` : transparence.
- `cohort_overlap_notes` : chevauchement potentiel de participants/publications.
- `population_directness_6_23m` : direct/partly_direct/indirect/not_applicable.
- `evidence_set_A_B_C` :
  - A : microbiome et croissance mesurés chez les mêmes participants ;
  - B : microbiome et alimentation/saison/expositions mesurés, sans résultat de croissance exploitable ;
  - C : alimentation/saison/expositions entériques et croissance, sans mesure du microbiome.
- `reviewer_1`, `reviewer_2`, `adjudication_status` : traçabilité des évaluateurs.
- `extraction_notes` : verbatim court, page/table/figure, ambiguïtés et décisions.

## Règles de preuve

1. Une association taxonomique, un potentiel fonctionnel inféré, une voie métagénomique et un métabolite effectivement mesuré sont quatre niveaux de preuve différents.
2. Une association transversale ne démontre pas la temporalité ; une prédiction ne démontre pas la causalité.
3. Une publication issue d'une cohorte déjà incluse ne constitue pas un échantillon indépendant.
4. Une étude d'enfants de 2–8 ans sans résultats séparables 6–23 mois est une preuve indirecte pour la question cible.
5. Les données de protocole décrivent des méthodes prévues, pas des résultats obtenus.
6. Les valeurs p ne remplacent pas les estimations d'effet et leurs intervalles de confiance.
7. Toute conversion d'âge, de score ou d'unité doit être documentée et vérifiable.

## Contrôle avant validation d'une ligne

- [ ] DOI/PMID ou référence vérifiée.
- [ ] Population, âge et effectifs cohérents avec le texte intégral.
- [ ] Cohorte parente identifiée ou marquée inconnue.
- [ ] Mesure microbiome classée au bon niveau (taxonomie/fonction/activité).
- [ ] Outcome de croissance distingué (niveau, changement, vitesse, binaire).
- [ ] Estimation, intervalle de confiance et ajustements extraits.
- [ ] Risque de biais évalué par domaines.
- [ ] Deuxième évaluateur et arbitrage documentés.
