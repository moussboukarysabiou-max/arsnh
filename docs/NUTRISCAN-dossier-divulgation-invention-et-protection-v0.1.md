# NUTRISCAN AFRICA — Dossier de divulgation d’invention et plan de protection
**Version :** 0.1 — **Date :** 31 décembre 2026  
**Statut :** document de travail confidentiel — ne constitue ni un dépôt de brevet, ni un avis juridique, ni une conclusion de nouveauté.

## 1. Objet du dossier
Ce document organise la description datée de la solution NUTRISCAN AFRICA, de ses composants techniques, des hypothèses de différenciation et des vérifications à effectuer avant toute divulgation publique ou démarche de propriété intellectuelle. Il complète le dossier de conception et la spécification IFANT.

## 2. Problème technique ciblé
Dans les environnements où les données nutritionnelles sont hétérogènes, incomplètes, produites à des périodes différentes et à des échelles géographiques non concordantes, un système d'analyse peut générer une conclusion apparemment précise alors que les éléments probants ne sont pas suffisamment documentés ou comparables.

Le problème ciblé n'est donc pas uniquement l'absence de données. Il concerne aussi le risque de produire une alerte ou une comparaison territoriale à partir de données dont la provenance, la période, la couverture, la méthode ou le dénominateur ne permettent pas une interprétation fiable.

## 3. Solution proposée
NUTRISCAN AFRICA est conçu comme un système d'aide à l'analyse et à la décision qui sépare explicitement :
- **IRE — Indice de Robustesse des Éléments probants :** qualification de la documentation et de l'admissibilité des données ;
- **SVN — Signal de Vigilance Nutritionnelle :** signal statistique exploratoire calculé sur une série d'indicateurs compatibles ;
- **décision de traitement :** analyser, demander une vérification, suspendre le calcul ou déclarer le résultat indéterminé.

Le système ne doit jamais transformer automatiquement une donnée manquante en zéro, ni présenter une anomalie statistique comme un diagnostic, une prévision ou une alerte officielle.

## 4. Architecture fonctionnelle à documenter
1. **Ingestion et provenance :** import de fichiers et enregistrement de l'organisme producteur, du document source, de la date d'extraction et du statut observé/estimé.
2. **Contrôle de qualité :** détection des valeurs manquantes, doublons possibles, dates invalides, unités incohérentes et dénominateurs absents.
3. **Harmonisation :** vérification de la définition de l'indicateur, de l'unité, de la période, de la population cible et du découpage géographique.
4. **Qualification IRE :** notation explicite des dimensions applicables et blocage lorsque des métadonnées critiques sont absentes ou invalides.
5. **Détection SVN :** méthodes robustes adaptées à la structure de la série, avec seuils pré-spécifiés et limites affichées.
6. **Matrice d'interprétation :** croisement du niveau de signal et de la robustesse documentaire, sans fusion opaque en un score unique.
7. **Vérification et audit :** journal des contrôles, version des règles, justification du statut et validation humaine avant diffusion.

## 5. Hypothèses de différenciation à tester — non revendications de nouveauté
Les éléments ci-dessous sont des hypothèses de contribution. Ils ne doivent pas être présentés comme nouveaux ou brevetables avant comparaison documentée avec les publications, brevets, logiciels et systèmes existants.

### H1 — Séparation formelle entre signal et fiabilité des preuves
Le système conserve deux axes indépendants et rend visible le cas « signal élevé / preuve faible » comme demande de vérification, plutôt que comme alerte confirmée.

### H2 — Blocage explicite des analyses non comparables
Le système empêche ou qualifie les agrégations lorsque les définitions, périodes, populations, unités ou limites géographiques ne sont pas suffisamment compatibles.

### H3 — Traçabilité de bout en bout
Chaque résultat peut être relié aux données sources, aux métadonnées, aux transformations, aux règles et à la version du calcul.

### H4 — Fonctionnement local et contexte de connectivité limitée
Le prototype privilégie le traitement local des fichiers et doit être évalué pour un usage hors connexion, sans synchronisation implicite ni transfert non autorisé.

### H5 — Workflow de vérification humaine
Le système transforme une anomalie en tâche de vérification documentée, avec statut, responsable, justification et historique, plutôt qu'en message d'alerte dépourvu de contexte.

## 6. Éléments techniques déjà matérialisés
À la date de cette version, le dépôt ARSNH contient :
- dossier de conception scientifique et technique v0.1 ;
- spécification méthodologique et algorithmique IFANT v0.1 ;
- prototype HTML local de démonstration ;
- jeu CSV synthétique explicitement identifié comme fictif ;
- guide du prototype ;
- rapport de contrôle technique statique ;
- rapport de tests fonctionnels simulés.

Les tests simulés ne sont pas des essais utilisateurs, des tests réels sur navigateur multi-appareils, ni une validation scientifique. Aucun résultat clinique, sanitaire ou opérationnel n'est revendiqué.

## 7. Plan de recherche d'antériorité
Effectuer et consigner des recherches distinctes dans les familles suivantes :

### 7.1 Brevets et demandes
- PATENTSCOPE (OMPI/WIPO) ;
- Espacenet (Office européen des brevets) ;
- Google Patents comme outil complémentaire de repérage ;
- bases nationales ou régionales pertinentes selon les territoires de protection envisagés.

Combinaisons de termes à rechercher en français et en anglais :
- nutrition surveillance / nutrition early warning / malnutrition early warning ;
- data quality scoring / evidence reliability index / data provenance scoring ;
- geospatial health surveillance / territorial risk mapping ;
- anomaly detection / robust time series / public health alert;
- interoperability / indicator harmonization / metadata validation ;
- offline-first health data / audit trail / human-in-the-loop decision support.

### 7.2 Publications scientifiques
- PubMed et Europe PMC ;
- Google Scholar ou OpenAlex pour élargir le repérage ;
- publications institutionnelles OMS, UNICEF, FAO, PAM, IPC et réseaux régionaux.

Rechercher les méthodes de surveillance nutritionnelle, les systèmes d'alerte précoce, les scores de qualité des données, les approches de provenance et les systèmes d'aide à la décision.

### 7.3 Produits et logiciels opérationnels
Examiner les fonctionnalités documentées, versions et limites de DHIS2, KoboToolbox, systèmes de surveillance nutritionnelle, plateformes géospatiales et outils d'alerte alimentaire. Ne pas déduire une fonctionnalité de la seule page marketing : obtenir une documentation technique ou une démonstration vérifiable.

### 7.4 Registre de recherche obligatoire
Pour chaque résultat, enregistrer : date de recherche, base, requête exacte, titre, auteur/déposant, date de priorité ou publication, juridiction, URL, résumé technique, revendications pertinentes, proximité avec H1–H5 et conclusion provisoire. Conserver les résultats négatifs et les requêtes sans résultat.

## 8. Critères d'analyse comparative
Évaluer chaque antériorité sur une grille identique :
- contrôle de provenance et de traçabilité ;
- qualification formelle de la qualité des preuves ;
- séparation du signal et de la fiabilité ;
- compatibilité des indicateurs et géographies ;
- méthodes d'anomalie et gestion de l'incertitude ;
- workflow humain et audit ;
- traitement local/hors connexion ;
- domaines d'application et utilisateurs ;
- limites documentées.

Une fonctionnalité déjà connue n'est pas différenciante par simple changement de nom. La contribution potentielle doit être définie au niveau d'une combinaison technique précise, de ses règles et de ses effets vérifiables.

## 9. Stratégie de propriété intellectuelle — à confirmer avec un spécialiste
- **Droit d'auteur :** conserver l'historique daté des versions du code, documents, schémas et contenus originaux. Il protège l'expression du logiciel, pas l'idée abstraite ou la méthode en tant que telle.
- **Brevet :** ne pas présumer qu'un algorithme, un score ou un logiciel « en tant que tel » est brevetable. L'éligibilité dépend des juridictions, de la formulation des revendications, du caractère technique et de l'état de la technique.
- **Secret d'affaires :** garder confidentiels les détails non publiés qui peuvent légitimement rester secrets, avec contrôle des accès et engagements adaptés.
- **Marque :** rechercher la disponibilité du nom NUTRISCAN AFRICA dans les classes et territoires pertinents avant investissement de marque.
- **Contrats et contributions :** clarifier les auteurs, développeurs, partenaires, licences des bibliothèques, droits sur les données et conditions de contribution.

Avant toute présentation publique détaillant une éventuelle invention brevetable, demander un avis à un conseil en propriété industrielle. Les règles de nouveauté et les effets d'une divulgation antérieure varient selon les juridictions.

## 10. Précautions immédiates
1. Ne pas publier de revendication de brevetabilité ou de nouveauté absolue.
2. Ne pas déposer de données personnelles ou de données de santé identifiantes dans le prototype.
3. N'utiliser que des jeux de données synthétiques ou dûment autorisés pour les démonstrations.
4. Distinguer clairement résultats observés, estimations modélisées et proxys contextuels.
5. Versionner les spécifications, jeux de tests et règles de calcul.
6. Obtenir les autorisations et accords nécessaires avant toute collecte ou partage de données.
7. Documenter les contributions et la titularité avant une candidature ou un partenariat.

## 11. Jalons de validation
| Jalon | Preuve attendue | Condition de passage |
|---|---|---|
| A. État de l'art | Registre sourcé brevets/publications/produits | Les antériorités proches sont analysées |
| B. Différenciation | Matrice H1–H5 vs antériorités | Une contribution précise et non exagérée est définie |
| C. Prototype | Tests navigateur, appareils et jeux synthétiques | Les fonctions annoncées passent les tests reproductibles |
| D. Validation méthodologique | Protocole pré-enregistré, experts, données autorisées | Performances et limites mesurées indépendamment |
| E. Protection | Avis professionnel, recherche de marque, contrats | Stratégie adaptée aux pays ciblés |
| F. Compétition | Note problème-solution-impact, démonstration, budget | Aucune affirmation non étayée dans le dossier |

## 12. Formulation publique prudente
« NUTRISCAN AFRICA est un prototype de recherche visant à renforcer la qualité, la comparabilité et l'interprétation des données nutritionnelles territoriales. Il explore une approche qui distingue la robustesse des éléments probants du signal statistique de vigilance, afin d'orienter la vérification humaine avant toute décision. »

## 13. Conclusion et limites
La piste la plus prometteuse à investiguer est la combinaison opérationnelle entre qualification des preuves, contrôle de comparabilité, détection de signaux et vérification humaine traçable. Sa nouveauté, son activité inventive, sa liberté d'exploitation, sa performance et son utilité en conditions réelles restent à établir. Ce dossier constitue une base de travail et non une conclusion juridique ou scientifique.
