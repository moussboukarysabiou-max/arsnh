# NUTRISCAN AFRICA — Protocole de validation scientifique et technique
**Version :** 0.1 — **Date :** 31 décembre 2026  
**Statut :** protocole de travail à faire examiner avant toute étude sur données réelles.

## 1. Objectif
Évaluer séparément la qualité documentaire (IRE), la détection de signaux (SVN), la comparabilité des indicateurs et l'utilité du workflow de vérification. Ce protocole ne présume pas que le prototype est validé.

## 2. Questions d'évaluation
Q1. L'IRE classe-t-il les dossiers documentaires de façon reproductible entre évaluateurs ?
Q2. Les règles de blocage empêchent-elles les calculs manifestement non interprétables ?
Q3. Le SVN détecte-t-il des anomalies connues sans générer un niveau excessif de fausses alertes ?
Q4. Les résultats restent-ils explicables, traçables et reproductibles ?
Q5. Les utilisateurs comprennent-ils la différence entre signal statistique, preuve robuste et alerte institutionnelle ?
Q6. Le traitement local fonctionne-t-il sur les équipements et navigateurs ciblés, y compris sans connexion ?

## 3. Phases et conditions préalables
### Phase A — Tests logiciels reproductibles
- Définir les navigateurs, systèmes d'exploitation et versions supportés.
- Tester import CSV, séparateurs, encodages, colonnes absentes, fichiers volumineux et valeurs extrêmes.
- Vérifier export JSON/CSV, conservation des valeurs manquantes et absence de transmission réseau non autorisée.
- Exécuter les tests unitaires et de non-régression sur chaque version.
- Consigner environnement, version, jeu d'essai, résultat attendu, résultat observé et anomalie.

### Phase B — Validation de l'IRE
- Constituer un échantillon de dossiers documentaires diversifiés, sans données personnelles.
- Élaborer un manuel de cotation avec définitions et exemples pour chaque dimension.
- Faire coter indépendamment chaque dossier par au moins deux évaluateurs formés.
- Mesurer l'accord inter-évaluateurs : kappa pondéré pour catégories ordinales, ICC si le score total est traité comme quantitatif et si les hypothèses sont satisfaites.
- Examiner les désaccords, les dimensions ambiguës et les effets de pondération.
- Tester la sensibilité du score aux métadonnées manquantes et aux règles de blocage.
- Ne fixer les seuils d'interprétation qu'après analyse empirique et validation experte.

### Phase C — Validation du SVN
- Définir à l'avance les indicateurs, unités, populations, périodicités et règles d'inclusion.
- Utiliser des séries synthétiques contrôlées pour vérifier les comportements attendus.
- Lorsque possible, utiliser des séries historiques autorisées, avec événements documentés et période de référence.
- Comparer plusieurs méthodes robustes adaptées aux propriétés de la série ; ne pas imposer une méthode unique à tous les indicateurs.
- Pré-spécifier les seuils avant l'évaluation finale.
- Mesurer sensibilité, spécificité, valeurs prédictives, taux de fausses alertes, délai de détection et stabilité aux données manquantes.
- Évaluer la performance par territoire et par période, sans mélanger des populations non comparables.
- Séparer les données de développement, de réglage et de test ; éviter toute fuite temporelle.

### Phase D — Comparabilité et intégrité
Créer des cas de test où l'on modifie volontairement :
- définition ou unité de l'indicateur ;
- tranche d'âge ou population cible ;
- période de référence ;
- limite géographique ;
- dénominateur ;
- statut observé, estimé ou modélisé ;
- provenance ou date d'extraction ;
- doublons et sources dérivées d'une même source primaire.

Résultat attendu : le système bloque, avertit ou conserve explicitement l'incertitude selon une règle documentée. Il ne doit pas harmoniser silencieusement des données incompatibles.

### Phase E — Utilisabilité et workflow
- Faire réaliser des tâches standardisées par des utilisateurs représentatifs : importer, qualifier, interpréter, demander une vérification et exporter un rapport.
- Observer les erreurs, le temps de réalisation, les incompréhensions et la charge cognitive.
- Vérifier que les utilisateurs ne confondent pas un signal exploratoire avec une alerte officielle.
- Recueillir les retours avec consentement et minimisation des données.
- Ne pas utiliser le système pour déclencher une intervention sanitaire réelle durant cette phase.

## 4. Jeux de données
Ordre recommandé :
1. données synthétiques générées pour tester les cas limites ;
2. jeux publics documentés, en respectant leurs licences et conditions ;
3. données institutionnelles autorisées, anonymisées ou agrégées ;
4. données opérationnelles réelles uniquement après autorisations, protocole éthique applicable et accord de gouvernance.

Chaque jeu doit avoir une fiche : propriétaire, licence/autorisation, période, couverture géographique, population, méthode, limites, variables, transformations et restrictions de diffusion.

## 5. Gouvernance et éthique
- Ne pas importer de noms, numéros, coordonnées ou identifiants directs de personnes.
- Évaluer le risque de ré-identification des petits agrégats géographiques.
- Appliquer minimisation, contrôle d'accès, durée de conservation et journalisation.
- Obtenir les autorisations institutionnelles et avis éthique requis avant toute collecte ou analyse de données sensibles.
- Documenter les conflits d'intérêts et les rôles des évaluateurs.
- Les décisions de santé publique restent sous la responsabilité des autorités compétentes.

## 6. Critères de réussite à pré-enregistrer
Les seuils numériques ne sont pas fixés dans cette version. Ils doivent être déterminés avant l'analyse confirmatoire, selon l'usage, la prévalence des événements, le coût des fausses alertes et les exigences des partenaires. Le rapport final doit publier les résultats négatifs et les limites, pas seulement les performances favorables.

## 7. Livrables obligatoires
- protocole daté et versionné ;
- dictionnaire des indicateurs et manuel de cotation IRE ;
- jeux d'essai synthétiques et scripts reproductibles ;
- registre des anomalies et décisions de correction ;
- rapport de validation logicielle ;
- rapport d'accord inter-évaluateurs ;
- rapport de performance SVN avec intervalles d'incertitude ;
- rapport d'utilisabilité ;
- avis de gouvernance des données et autorisations applicables ;
- décision documentée : poursuivre, corriger, limiter l'usage ou arrêter.

## 8. Limites actuelles
Le prototype existant a fait l'objet de contrôles statiques et de tests fonctionnels simulés. Ces résultats ne remplacent pas les tests sur navigateurs réels, l'évaluation indépendante, l'analyse sur données représentatives ni la validation prospective. Tant que ces étapes ne sont pas réalisées, NUTRISCAN AFRICA reste un prototype expérimental d'aide à l'analyse, sans statut d'outil officiel d'alerte, de diagnostic ou de prévision.
