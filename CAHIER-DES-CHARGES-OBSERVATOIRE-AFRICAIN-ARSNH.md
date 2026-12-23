# ARSNH — Cahier des charges scientifique de l'Observatoire africain de la nutrition et de la santé

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** spécification scientifique et fonctionnelle. Ce document ne signifie pas que les données ou connecteurs sont déjà intégrés en production.

## 1. Vision et mandat

L'Observatoire africain de la nutrition et de la santé (OANS-ARSNH) est un dispositif de documentation, d'analyse descriptive et de visualisation des données nutritionnelles, alimentaires, démographiques et sanitaires disponibles pour les pays africains.

Sa mission est de rendre les données publiques plus accessibles, comparables et interprétables, tout en conservant leur provenance et leurs limites. Il ne constitue ni une autorité statistique nationale, ni un système de surveillance sanitaire en temps réel, ni un substitut aux instituts nationaux de statistique ou aux ministères.

## 2. Principes scientifiques obligatoires

1. **Traçabilité :** chaque valeur doit être reliée à une source primaire ou institutionnelle identifiable.
2. **Métadonnées :** afficher définition, unité, population, période, géographie, méthode et date d'extraction lorsque disponibles.
3. **Comparabilité :** ne comparer que des indicateurs dont les définitions, populations et méthodes sont suffisamment compatibles.
4. **Transparence :** distinguer valeur observée, estimation modélisée, projection et donnée administrative.
5. **Incertitude :** afficher intervalles de confiance ou marges d'erreur lorsqu'ils sont fournis.
6. **Non-invention :** ne jamais remplacer une donnée absente par zéro, ni fabriquer une valeur, une année ou une source.
7. **Révision :** conserver la date de mise à jour et signaler les révisions des sources.
8. **Éthique :** ne publier aucune donnée individuelle identifiable.

## 3. Périmètre géographique

Le périmètre couvre les pays du continent africain, et non uniquement le Niger et le Burkina Faso. Le référentiel pays doit utiliser les codes ISO 3166-1 alpha-3 et conserver les variantes de nom et les changements de frontières pertinents.

Exemples de codes à distinguer :
- Niger : NER
- Burkina Faso : BFA
- Nigeria : NGA

Les agrégats régionaux (Afrique de l'Ouest, Afrique centrale, Afrique de l'Est, Afrique australe, Afrique du Nord, continent) doivent préciser la liste des pays et la méthode d'agrégation utilisée. Les territoires et statuts particuliers doivent être documentés plutôt que silencieusement assimilés.

## 4. Domaines et familles d'indicateurs

### 4.1 État nutritionnel
- Retard de croissance chez les enfants de moins de cinq ans.
- Émaciation et surpoids chez les enfants.
- Faible poids de naissance, si la définition et la source sont explicites.
- Anémie par groupe de population.
- Insuffisance pondérale et autres indicateurs disponibles.

Pour chaque indicateur anthropométrique, conserver la référence de croissance, la tranche d'âge, le seuil, le dénominateur et la méthode de calcul.

### 4.2 Nutrition maternelle et reproductive
- Anémie chez les femmes en âge de procréer et femmes enceintes, selon disponibilité.
- Statut nutritionnel maternel lorsque mesuré.
- Supplémentation et soins prénatals lorsque les définitions sont comparables.
- Allaitement maternel et pratiques d'alimentation du nourrisson.

### 4.3 Alimentation et diversité alimentaire
- Diversité alimentaire minimale des enfants de 6–23 mois (MDD, 8 groupes, seuil OMS/UNICEF applicable à la définition 2021).
- Diversité alimentaire minimale des femmes de 15–49 ans (MDD-W, 10 groupes, seuil ≥5).
- Consommation de groupes alimentaires et fréquence alimentaire lorsque la source le permet.
- Disponibilité et accessibilité alimentaire, en les distinguant des mesures de consommation individuelle.

Ne pas comparer directement des indicateurs issus de questionnaires, périodes de rappel ou définitions différents sans harmonisation documentée.

### 4.4 Sécurité alimentaire et moyens d'existence
- Prévalence de l'insécurité alimentaire selon les échelles et définitions disponibles.
- Indicateurs de consommation alimentaire et de stratégies d'adaptation.
- Prix des denrées et disponibilité alimentaire.
- Chocs, saisonnalité et vulnérabilité.

Toujours identifier l'instrument (par exemple FIES, HFIAS ou autre) et éviter de traiter des échelles différentes comme interchangeables.

### 4.5 Systèmes alimentaires et environnement
- Production agricole et disponibilité des aliments.
- Pertes et gaspillage lorsque les données existent.
- Eau, assainissement et hygiène.
- Exposition aux chocs climatiques et vulnérabilité.
- Environnement alimentaire et politiques publiques.

### 4.6 Santé publique et démographie
- Mortalité infantile et maternelle, avec distinction entre estimations et enregistrements.
- Vaccination, maladies diarrhéiques et infections pertinentes.
- Population, fécondité et structure par âge.
- Accès aux services de santé.

## 5. Sources de données candidates

Les sources suivantes sont candidates et doivent être vérifiées indicateur par indicateur avant intégration :
- OMS / Global Health Observatory.
- UNICEF / Data Warehouse et bases nutritionnelles.
- FAO / FAOSTAT, SOFI et FIES.
- Banque mondiale / World Development Indicators.
- DHS Program.
- MICS / UNICEF.
- PAM / WFP et analyses de sécurité alimentaire.
- HDX, sous réserve de qualité, licence et provenance de chaque jeu.
- CILSS / AGRHYMET.
- Africa CDC et organismes régionaux.
- Instituts nationaux de statistique et ministères compétents.

Pour chaque source, documenter : organisme, jeu de données, URL, licence/conditions, couverture géographique, période, fréquence de mise à jour, format, méthode d'accès, restrictions et responsable de la vérification.

## 6. Fiche normalisée d'un indicateur

Chaque indicateur doit comporter au minimum :
- identifiant interne stable ;
- nom court et libellé complet ;
- définition exacte ;
- formule ou méthode de calcul ;
- unité ;
- numérateur et dénominateur si pertinents ;
- population et tranche d'âge ;
- sexe ou sous-groupe ;
- géographie et code ISO ;
- année/période de référence ;
- valeur et unité ;
- type de donnée (observée, estimée, projetée, administrative) ;
- source et identifiant de la source ;
- date de publication et date d'accès ;
- incertitude et limites ;
- statut de validation interne ;
- historique des révisions.

Une donnée sans métadonnées suffisantes doit être marquée « métadonnées incomplètes » et exclue des comparaisons automatiques.

## 7. Fonctionnalités de la plateforme

### A. Tableau de bord continental
- Synthèse des indicateurs disponibles.
- Couverture des pays et des années.
- Dernière mise à jour par source.
- Alertes sur données manquantes ou anciennes.
- Aucun classement global trompeur des pays.

### B. Profil pays
- Fiche pays avec contexte démographique.
- Indicateurs par domaine et période.
- Graphiques de tendance.
- Sources et méthodologies associées.
- Comparaison régionale facultative avec pays comparables.

### C. Comparateur
- Sélection de deux ou plusieurs pays.
- Sélection d'un indicateur et d'une période.
- Contrôle de comparabilité.
- Affichage des valeurs manquantes sans les imputer.
- Avertissement si les années ou méthodes diffèrent.
- Téléchargement des données et métadonnées utilisées.

### D. Cartographie
- Carte par indicateur et année.
- Légende indiquant unité, classes et données manquantes.
- Possibilité de consulter la source depuis chaque pays.
- Les frontières et agrégations doivent être documentées.
- Ne pas représenter une valeur manquante par une valeur nulle.

### E. Séries temporelles
- Courbes par pays et indicateur.
- Distinction des observations, estimations et projections.
- Ruptures de série signalées.
- Intervalles d'incertitude affichés lorsqu'ils sont fournis.

### F. Téléchargement et citation
- CSV et XLSX pour les tableaux.
- JSON pour les échanges structurés si utile.
- Fiche de citation incluant source, titre du jeu, version, URL, date d'accès et indicateur.
- Export groupé limité aux données publiques et aux licences autorisées.

### G. Notes pays et dossiers analytiques
- Synthèses descriptives rédigées et relues.
- Méthodes et limites explicites.
- Références primaires.
- Date de rédaction et de révision.
- Validation éditoriale avant publication.

## 8. Architecture de données conceptuelle

À confronter au dépôt et au schéma Supabase avant développement :
- country_reference ;
- indicator_catalogue ;
- data_sources ;
- datasets ;
- indicator_observations ;
- geographic_areas ;
- data_quality_checks ;
- dataset_versions ;
- country_profiles ;
- analytical_briefs ;
- editorial_reviews.

Ne pas créer ces tables si une structure existante répond déjà au besoin. Éviter de copier des jeux complets lorsque le lien et les métadonnées suffisent. Conserver les fichiers bruts dans un stockage versionné seulement lorsque la licence et les besoins le permettent.

## 9. Contrôle qualité

Contrôles automatisables :
- codes pays valides ;
- unités cohérentes ;
- années et périodes plausibles ;
- doublons de clé pays–indicateur–période–sous-groupe ;
- valeurs hors bornes documentées ;
- valeurs manquantes ;
- changement de définition ;
- discordance entre source et métadonnées.

Une valeur suspecte doit être signalée et mise en quarantaine pour revue, pas corrigée automatiquement sans justification. Les règles de bornes doivent être propres à chaque indicateur.

## 10. Gouvernance et rôles

- Visiteur : consultation des pages publiques.
- Analyste : préparation de jeux et fiches selon autorisation.
- Vérificateur : contrôle des sources et métadonnées.
- Responsable scientifique : validation des fiches et analyses.
- Administrateur : gestion des comptes et paramètres techniques.

Séparer le rôle technique d'administration du rôle éditorial scientifique. Chaque modification de donnée, métadonnée ou publication doit être traçable.

## 11. Sécurité et conformité

- RLS et contrôle serveur pour tout contenu non public.
- Secrets et clés API uniquement côté serveur.
- Journal d'audit sans données sensibles inutiles.
- Sauvegardes et procédure de restauration testée.
- Respect des licences et conditions des fournisseurs.
- Aucun dépôt de données personnelles de participants dans l'observatoire public.
- Les exports respectent les autorisations et licences.

## 12. Tests de recette

1. NER, BFA et NGA sont correctement distingués.
2. Une valeur sans source est rejetée ou mise en quarantaine.
3. Une donnée manquante n'est jamais affichée comme zéro.
4. Une estimation est distinguée d'une mesure observée.
5. Une comparaison incompatible déclenche un avertissement.
6. Une série temporelle indique les changements de définition.
7. Les exports contiennent les métadonnées et la provenance.
8. Les cartes affichent clairement les pays sans données.
9. Un utilisateur non autorisé ne peut modifier les données validées.
10. Les pages sont utilisables sur mobile et ordinateur.

## 13. Feuille de route de réalisation

**Lot 1 — Référentiel pays et catalogue d'indicateurs.**  
Définir les identifiants, définitions, unités et populations de référence.

**Lot 2 — Registre des sources.**  
Documenter les jeux candidats, licences, accès et fréquences de mise à jour.

**Lot 3 — Import pilote contrôlé.**  
Choisir un petit ensemble d'indicateurs et quelques pays pour valider le pipeline, sans présenter ce pilote comme couverture continentale complète.

**Lot 4 — Profils pays et tableaux.**  
Créer les fiches et séries avec métadonnées.

**Lot 5 — Comparateur et cartographie.**  
Ajouter les visualisations seulement après validation de comparabilité.

**Lot 6 — Gouvernance éditoriale et exports.**  
Mettre en place la revue, l'historique et les citations.

**Lot 7 — Extension continentale.**  
Étendre pays, indicateurs et séries selon la disponibilité réelle des données.

## 14. Décision scientifique

L'observatoire privilégie la qualité, la comparabilité et la traçabilité plutôt que le volume brut de chiffres. La couverture annoncée doit toujours correspondre à la couverture effectivement vérifiée. Chaque graphique doit permettre à l'utilisateur de retrouver la définition et la source de la donnée.
