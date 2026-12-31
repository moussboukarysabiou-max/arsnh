# NUTRISCAN AFRICA — Note de divulgation technique de l’invention (brouillon)

**Version :** 0.1 — 31 décembre 2026  
**Statut :** document de travail préparatoire ; ni avis juridique, ni recherche d’antériorité achevée, ni revendication de brevetabilité.  
**Diffusion :** restreinte jusqu’à décision explicite de publication.

## 1. Objet

Décrire de manière traçable la contribution technique envisagée pour NUTRISCAN AFRICA : un dispositif d’analyse et d’aide à la décision pour la vigilance nutritionnelle territoriale, conçu pour fonctionner avec des données hétérogènes, incomplètes, de qualité variable et parfois collectées hors connexion.

Le système doit empêcher qu’un signal statistique soit présenté comme une alerte fiable lorsque la preuve disponible est insuffisante.

## 2. Problème technique à résoudre

Les dispositifs de surveillance et tableaux de bord peuvent agréger des indicateurs issus de sources, périodes, unités, couvertures géographiques et méthodes différentes. Dans un contexte de données lacunaires, trois risques en découlent :

1. une variation statistique peut être interprétée comme une dégradation nutritionnelle alors qu’elle résulte d’un changement de couverture, de méthode ou de source ;
2. une donnée fragile peut être présentée avec un niveau de certitude excessif ;
3. les décideurs ne disposent pas toujours d’une trace structurée permettant de retrouver la provenance, les transformations, les limites et les validations d’un indicateur.

La cible technique est donc la séparation explicite entre **la qualité de la preuve** et **l’intensité du signal observé**.

## 3. Contribution technique candidate

### 3.1 Deux axes indépendants

- **IRE — Indice de robustesse des éléments de preuve :** décrit la complétude, la traçabilité, la cohérence, la couverture, l’actualité et la comparabilité des données. Les dimensions, règles de calcul et seuils restent à valider.
- **SVN — Signal de vigilance nutritionnelle :** décrit une variation ou anomalie statistique observée dans une série comparable. Il ne constitue ni diagnostic, ni prévision, ni confirmation causale.

L’IRE et le SVN ne sont pas fusionnés en un score unique opaque.

### 3.2 Matrice de décision explicable

| Robustesse de la preuve (IRE) | Signal (SVN) | Interprétation opérationnelle candidate |
|---|---|---|
| Suffisante | Signal élevé | Examiner et faire vérifier le signal selon le protocole local |
| Insuffisante | Signal élevé | Priorité à la vérification des données ; ne pas qualifier d’alerte confirmée |
| Suffisante | Signal faible ou absent | Pas de signal statistique détecté dans les limites de la série |
| Insuffisante | Indéterminé | Données insuffisantes pour conclure |

Les catégories et règles d’action doivent être définies avec les utilisateurs, les autorités compétentes et les protocoles de surveillance applicables.

### 3.3 Passeport de preuve

Chaque indicateur analysé peut être accompagné d’un objet structuré contenant notamment :
- identifiant et définition de l’indicateur ;
- source, producteur, date d’extraction et référence ;
- territoire, période, unité et population couverte ;
- méthode de collecte et de transformation ;
- couverture, données manquantes et limites ;
- contrôles réalisés et statut de revue ;
- version du calcul et commentaire de décision.

Le prototype utilise actuellement un export/import JSON local. Il ne fournit pas encore de signature numérique, de registre central, de vérification automatique des sources ou de chaîne de conservation cryptographique.

## 4. Chaîne fonctionnelle envisagée

1. Importer des données tabulaires ou une saisie de terrain.
2. Contrôler le schéma, les unités, les périodes, les valeurs manquantes et les incohérences.
3. Documenter la provenance et produire le passeport de preuve.
4. Évaluer séparément les dimensions de robustesse de la preuve.
5. Analyser les séries comparables pour rechercher des signaux statistiques exploratoires.
6. Croiser les deux axes dans une matrice explicable.
7. Présenter les limites, les vérifications nécessaires et les éléments de décision.
8. Exporter un rapport et conserver les versions des données, paramètres et résultats.

Les extensions géospatiales, climatiques, alimentaires, économiques et sanitaires sont des pistes de développement ; elles ne doivent pas être présentées comme déjà implémentées.

## 5. Effet technique recherché et critères de démonstration

L’effet recherché est de réduire les fausses interprétations dues à la confusion entre anomalie statistique et fiabilité des données, tout en améliorant la traçabilité de l’analyse.

À démontrer par des essais comparatifs :
- même signal simulé avec niveaux de qualité documentaire différents ;
- changement de méthode ou de couverture sans changement réel de situation ;
- valeurs aberrantes, séries courtes, données manquantes et médiane absolue des écarts nulle ;
- données de territoires et périodes non comparables ;
- import/export et conservation des métadonnées ;
- capacité d’un utilisateur à comprendre pourquoi un résultat est signalé comme incertain.

Aucun gain quantitatif n’est revendiqué à ce stade.

## 6. Hypothèses de différenciation à tester

Ces éléments sont des **hypothèses de recherche d’antériorité**, pas des constats de nouveauté :
- séparation formalisée entre robustesse de la preuve et signal de vigilance ;
- règle empêchant la promotion d’un signal fort mais peu fiable en alerte confirmée ;
- passeport de preuve relié au résultat d’analyse et à ses limites ;
- chaîne de décision reproductible adaptée aux données territoriales hétérogènes et aux environnements à connectivité limitée.

Il faudra comparer ces hypothèses aux systèmes de surveillance nutritionnelle, systèmes d’information sanitaire, outils SIG, plateformes d’alerte précoce, méthodes de qualité des données, registres de provenance et brevets pertinents.

## 7. État réel du prototype au 31 décembre 2026

**Présent dans le dépôt :**
- prototype HTML autonome d’analyse exploratoire IFANT ;
- contrôles de qualité de données et cotation IRE manuelle ;
- détection exploratoire de valeurs atypiques dans les séries ;
- matrice IRE/SVN ;
- passeport de preuve JSON local ;
- import du passeport dans le prototype IFANT ;
- script de contrôle statique et workflow GitHub Actions.

**Non démontré ou non implémenté :**
- validation scientifique et épidémiologique ;
- performances prédictives ou réduction mesurée des fausses alertes ;
- essais réels sur navigateurs, appareils et jeux de données opérationnels ;
- collecte terrain hors ligne synchronisée avec serveur ;
- géospatial multi-couches opérationnel ;
- intégrations automatiques aux systèmes nationaux ;
- registre de preuves signé ou infalsifiable ;
- recherche d’antériorité exhaustive et avis de brevetabilité.

Le workflow GitHub Pages a terminé avec succès pour le commit correctif du 31 décembre 2026. Le contrôle automatisé NUTRISCAN doit encore être exécuté avec succès ; aucune réussite CI n’est attestée ici.

## 8. Plan de recherche d’antériorité

Rechercher dans les bases brevets et littérature scientifique/technique, en français et en anglais, avec combinaisons de termes :

- nutrition surveillance / nutrition early warning / food security early warning ;
- data quality / evidence reliability / confidence scoring / provenance ;
- anomaly detection / robust statistics / health surveillance ;
- geospatial decision support / territorial health intelligence ;
- offline-first data collection / data lineage / evidence passport.

Bases à examiner : WIPO PATENTSCOPE, Espacenet, Google Patents, Lens (selon accès), PubMed, Google Scholar, dépôts institutionnels et documentation officielle des plateformes existantes.

Pour chaque document : titre, auteur/titulaire, date de priorité ou publication, juridiction, statut si brevet, revendications ou passages pertinents, éléments communs, différences et incidence possible. Une recherche par mots-clés seule ne suffit pas : les revendications et familles de brevets doivent être analysées.

## 9. Précautions de propriété intellectuelle

- Tenir un journal daté des contributions, versions, essais et personnes ayant participé à la conception.
- Conserver les commits, cahiers de laboratoire, jeux de tests et décisions de conception.
- Identifier les auteurs, inventeurs potentiels, titulaires et conditions de financement avant tout dépôt.
- Vérifier les droits sur les données, logiciels, bibliothèques, cartes et contenus tiers.
- Éviter toute divulgation publique détaillée avant avis d’un conseil en propriété industrielle dans les juridictions visées.
- Ne pas confondre protection du logiciel, droit d’auteur, secret d’affaires et brevet d’invention.

## 10. Décisions à prendre avant un dépôt

1. Définir précisément la contribution technique revendiquée et les variantes.
2. Terminer la recherche d’antériorité et établir un tableau de comparaison.
3. Concevoir des essais démontrant l’effet technique, avec jeux de données documentés.
4. Fixer les pays de protection et vérifier les règles de nouveauté applicables.
5. Faire examiner la divulgation et les revendications par un professionnel qualifié.
6. Déterminer les inventeurs et le titulaire légitime avant le dépôt.

---
**Conclusion provisoire :** NUTRISCAN AFRICA possède une direction technique cohérente autour de la séparation IRE/SVN et de la traçabilité par passeport de preuve. La nouveauté, l’activité inventive, l’applicabilité industrielle et la brevetabilité restent entièrement à établir au regard des antériorités et des essais.
