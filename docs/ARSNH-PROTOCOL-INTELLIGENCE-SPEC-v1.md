# ARSNH PROTOCOL INTELLIGENCE — Spécification fonctionnelle v1.0

Statut : spécification de conception. Ce document ne prétend pas qu'un moteur automatisé est déjà déployé.

## 1. Finalité
Aider les étudiants, chercheurs et professionnels à contrôler la cohérence interne d'un protocole de recherche, particulièrement en nutrition humaine, santé publique et sciences des populations. L'outil est une aide à la revue, pas un comité scientifique, un avis éthique, ni un substitut à l'encadrement.

## 2. Parcours utilisateur
1. Sélectionner ou créer un projet dans ARSNH Workspace.
2. Renseigner question, objectifs, hypothèses (si pertinentes), devis, population, critères, échantillonnage, mesures et plan d'analyse.
3. Définir le dictionnaire des variables.
4. Construire la matrice objectifs–variables.
5. Lancer le contrôle et examiner chaque observation.
6. Corriger ou marquer une observation « à discuter avec l'encadreur ».
7. Exporter un rapport de revue daté, avec les limites et les éléments non renseignés.

## 3. Dimensions de contrôle

### A. Question et objectifs
- Question explicite, délimitée et investigable.
- Objectif général compatible avec la question.
- Objectifs spécifiques formulés avec un verbe opérationnel et un objet identifiable.
- Pas d'objectif spécifique vide ou simplement répété.
- Les objectifs descriptifs, analytiques, qualitatifs ou d'intervention ne doivent pas être évalués avec les mêmes règles.

### B. Devis et temporalité
- Le devis annoncé doit être compatible avec la temporalité et les mesures décrites.
- Une étude transversale ne doit pas être présentée comme démontrant à elle seule une causalité temporelle.
- Une cohorte doit expliciter suivi, temps zéro, issue et pertes de suivi.
- Un cas-témoins doit préciser définition des cas, sélection des témoins et période de référence.
- Un essai doit documenter allocation, comparateur, suivi et analyse selon le protocole.

### C. Population et échantillonnage
- Population cible, population source et unité d'analyse distinguées.
- Critères d'inclusion et d'exclusion définis.
- Cadre et méthode d'échantillonnage précisés.
- Taille d'échantillon associée à un objectif principal et à une méthode justifiée.
- Paramètres du calcul (hypothèses, précision, puissance si comparaison, effet de plan, correction de population finie, non-réponse) visibles et traçables.
- Le calculateur de proportion ne doit pas être présenté comme universel : les comparaisons, études qualitatives, grappes, essais et modèles complexes nécessitent d'autres approches.

### D. Variables et mesures
- Chaque variable possède un nom, une définition opérationnelle, un type et, si pertinent, une unité ou des modalités.
- Les variables principales et secondaires sont identifiées.
- Les indicateurs composites précisent formule, seuils, période de rappel et source méthodologique.
- Les unités et catégories sont cohérentes avec les instruments de collecte.
- Les données personnelles directement identifiantes ne sont pas attendues dans le Workspace local.

### E. Plan d'analyse
- Chaque objectif analytique est relié à une issue, une exposition ou des variables descriptives clairement définies.
- Les méthodes sont compatibles avec le type de variable, le plan d'échantillonnage et les hypothèses.
- Les tests paramétriques doivent être accompagnés de vérifications pertinentes et d'alternatives lorsque les hypothèses ne sont pas satisfaites.
- Les analyses multivariées doivent expliciter la stratégie de sélection et les facteurs de confusion justifiés scientifiquement.
- Les données manquantes, analyses de sensibilité, pondérations et effets de grappe sont abordés lorsqu'ils sont pertinents.
- Une association statistique ne doit pas être interprétée automatiquement comme un effet causal.

### F. Éthique, données et faisabilité
- Comité compétent, autorisation administrative et consentement sont documentés séparément.
- L'outil ne délivre aucune autorisation et ne transforme jamais un champ renseigné en preuve d'approbation.
- Confidentialité, minimisation, pseudonymisation, contrôle d'accès, conservation et partage des données sont planifiés.
- Le calendrier, les ressources, la formation et l'assurance qualité sont réalistes.

## 4. Niveaux de signalement
- **Bloquant technique** : champ requis absent pour générer le rapport ou structure de données invalide.
- **À vérifier** : incohérence probable ou information manquante qui compromet l'interprétation.
- **Attention méthodologique** : risque de biais, de confusion ou d'inadéquation possible.
- **Suggestion** : amélioration rédactionnelle ou documentation complémentaire.
- **Non évalué** : le moteur ne dispose pas des informations suffisantes.

Aucun score global opaque ne doit masquer une faiblesse critique. Si un indice de complétude est ajouté, il mesure uniquement les champs renseignés et ne représente pas une note de qualité scientifique.

## 5. Exigences de traçabilité
Chaque observation doit contenir : identifiant de règle, dimension, niveau, texte explicatif, champ(s) concernés, justification, recommandation, version du référentiel et date du contrôle. L'utilisateur doit pouvoir contester, annoter ou ignorer une suggestion avec justification. Les résultats ne doivent jamais modifier automatiquement le protocole.

## 6. Références méthodologiques à intégrer après vérification
Les référentiels devront être consultés dans leurs versions officielles et datés dans le produit : STROBE pour études observationnelles, CONSORT pour essais randomisés, PRISMA pour revues systématiques, COREQ/SRQR pour recherche qualitative, SPIRIT pour protocoles d'essais, ainsi que les recommandations OMS/UNICEF applicables aux indicateurs nutritionnels. Le moteur devra afficher le référentiel pertinent et son champ d'application ; il ne devra pas appliquer une checklist hors contexte.

## 7. Confidentialité et sécurité
- Mode local : données enregistrées uniquement dans le navigateur ; avertissement explicite et sauvegarde exportable.
- Mode connecté futur : authentification, autorisation côté serveur, RLS, contrôle d'appartenance aux projets, journaux d'accès et URLs signées pour fichiers privés.
- Aucun secret Supabase dans le navigateur.
- Tests obligatoires : séparation stricte entre utilisateurs, révocation effective des accès, interdiction d'écriture pour lecteurs, validation serveur de chaque opération.
- Ne pas stocker de données nominatives de participants ni de dossiers médicaux identifiables dans la première version.

## 8. Critères d'acceptation avant annonce publique
1. Règles unitaires documentées et testées sur cas positifs et négatifs.
2. Cas d'études descriptives, analytiques, qualitatives, essais et revues systématiques testés séparément.
3. Aucune recommandation de test statistique sans vérification du type de variable et du devis.
4. Aucune invention de référence, autorisation éthique ou résultat.
5. Export du rapport lisible et daté.
6. Aucune modification automatique du contenu de recherche.
7. Tests navigateur, accessibilité de base et contrôle mobile réussis.
8. En mode connecté, tests de sécurité multi-comptes validés avant ouverture.

## 9. Feuille de route
- Lot 1 : revue déterministe des champs et matrice objectifs–variables.
- Lot 2 : règles méthodologiques par type de devis.
- Lot 3 : cohérence variables–indicateurs–analyses.
- Lot 4 : rapport de revue exportable et historique.
- Lot 5 : intégration IA facultative avec références vérifiables et validation humaine.
- Lot 6 : synchronisation sécurisée après audit du schéma Supabase réel.

