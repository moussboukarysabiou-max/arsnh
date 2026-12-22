# ARSNH — Plan d'audit et de validation statistique externe
Version 1.0 — 22 décembre 2026

## 1. Objet et statut

Ce document définit les contrôles nécessaires avant de présenter le Laboratoire de données ARSNH comme un outil statistique validé. Il ne constitue pas une certification et ne prouve pas que les comparaisons avec R ou IBM SPSS ont été exécutées.

Statuts autorisés dans le rapport :
- **Réussi** : test exécuté, résultat archivé et tolérance respectée.
- **Échec** : test exécuté et résultat hors tolérance ou comportement incorrect.
- **Non exécuté** : environnement ou logiciel de référence indisponible.
- **Non applicable** : méthode non implémentée, avec justification.
- **À investiguer** : résultat ambigu ou dépendant d'une convention non documentée.

Aucun statut « validé » ne doit être attribué à une méthode sur la seule base d'un test unitaire interne.

## 2. Règles communes de comparaison

Pour chaque jeu de données, archiver : fichier source immuable, empreinte SHA-256, dictionnaire des variables, règles de codage, version du navigateur, version du laboratoire, version de R et sessionInfo(), édition/version d'IBM SPSS, options et syntaxe exécutée.

Comparer les valeurs non arrondies. Les tableaux affichés peuvent être arrondis, mais les tests doivent utiliser les valeurs pleine précision.

Tolérances initiales pour les calculs déterministes en double précision :
- statistiques descriptives : écart absolu <= 1e-10 lorsque les algorithmes et conventions sont identiques ;
- statistiques de test et degrés de liberté : écart absolu <= 1e-8 ;
- p-values : écart absolu <= 1e-10, sauf approximation ou algorithme différent documenté ;
- coefficients et erreurs-types des modèles : écart absolu <= 1e-7 lorsque la même méthode d'estimation et les mêmes critères de convergence sont utilisés.
Ces tolérances doivent être adaptées si les logiciels utilisent des algorithmes différents. Toute adaptation doit être justifiée et consignée avant l'analyse.

## 3. Matrice de validation minimale

### 3.1 Données et qualité
Vérifier : import CSV UTF-8/BOM, séparateurs virgule/point-virgule/tabulation, guillemets échappés, accents, lignes vides, valeurs manquantes, valeurs non numériques, doublons, identifiants, catégories inattendues, bornes impossibles et variables constantes. Les données originales doivent rester intactes ; le nettoyage doit être traçable et réversible.

### 3.2 Statistiques descriptives
Comparer N valide, N manquant, moyenne, médiane, variance, écart-type (échantillon ou population explicitement indiqué), minimum, maximum, quantiles et intervalles de confiance. Documenter la convention de quantiles (notamment type 7 de R si c'est la convention retenue).

### 3.3 Tests sur deux groupes
Pour le test t de Welch, vérifier l'hypothèse bilatérale/unilatérale, la différence de moyennes, l'erreur-type, les degrés de liberté de Welch–Satterthwaite, la statistique t, la p-value et l'intervalle de confiance. Tester tailles d'échantillon inégales, variances inégales, données manquantes et variance nulle.

### 3.4 Tableaux de contingence
Comparer effectifs observés, effectifs attendus, marges, pourcentages (ligne/colonne/total), statistique de Pearson, degrés de liberté, p-value et V de Cramér. Pour les résidus ajustés, documenter précisément la formule utilisée.
Pour Fisher, tester les tableaux 2x2 et les conventions bilatérales. Les tables plus grandes et les limites de calcul doivent être explicitement documentées. Ne jamais remplacer silencieusement Fisher par le chi-deux.

### 3.5 ANOVA et comparaisons multiples
Pour Welch ANOVA, comparer statistique, degrés de liberté numérateur/dénominateur et p-value. Pour Brown–Forsythe, vérifier la transformation en écarts absolus à la médiane de groupe puis l'ANOVA correspondante. Pour Holm, comparer les p-values ajustées et l'ordre de correction ; conserver aussi les p-values brutes.

### 3.6 Corrélations et tests non paramétriques
Tester Pearson, Spearman avec ex æquo, Mann–Whitney avec ex æquo et approximation exacte/asymptotique clairement indiquée. Vérifier les effectifs, coefficients/statistiques, p-values et intervalles disponibles.

### 3.7 Régression
Pour la régression linéaire : coefficients, erreurs-types, statistiques, p-values, IC, résidus, R², R² ajusté et diagnostics. Pour la régression logistique : codage de l'événement, lien logit, convergence, coefficients, erreurs-types, IC, odds ratios, déviance et diagnostics. Tester séparation complète/quasi complète, prédicteurs colinéaires, classes déséquilibrées et données manquantes.

### 3.8 Validation croisée
Pour toute validation croisée, figer la graine, la définition des plis, la stratification, la règle d'imputation et le prétraitement. Chaque pli doit être ajusté uniquement sur les observations d'entraînement. Les prédictions du pli test doivent être recalculées à partir des coefficients du modèle ajusté sur ce pli ; aucune probabilité calculée sur l'échantillon d'entraînement ne peut être réutilisée comme prédiction test. Archiver les prédictions hors pli, les identifiants, les métriques et la matrice de confusion. Signaler que les résultats peuvent varier si les générateurs aléatoires ou algorithmes de pli diffèrent entre logiciels.

## 4. Exports et intégrité

Pour CSV : vérifier encodage, séparateur, guillemets, nombre de lignes/colonnes et réimport sans perte.
Pour XLSX : vérifier l'archive ZIP/OOXML, les noms de feuilles, les dimensions, les types de cellules, les valeurs manquantes et les formules éventuelles.
Pour DOCX : vérifier l'archive ZIP/OOXML, l'ouverture du document, les tableaux, les caractères accentués et la cohérence des nombres avec le rapport.
Pour PNG : vérifier signature, dimensions, lisibilité, axes, légendes et absence de texte coupé.
Un contrôle de signature binaire seul ne suffit pas à valider l'intégrité fonctionnelle d'un export.

## 5. Jeux de tests obligatoires

Préparer des jeux distincts, minimaux et reproductibles :
1. données continues équilibrées et non équilibrées ;
2. variances égales puis très différentes ;
3. données catégorielles avec effectifs attendus faibles ;
4. tableau 2x2 pour Fisher ;
5. groupes avec distributions asymétriques et valeurs extrêmes ;
6. valeurs manquantes MCAR et profils de manquants différenciés ;
7. observations dupliquées et identifiants invalides ;
8. variables constantes, séparation logistique et colinéarité ;
9. données avec ex æquo pour Spearman et Mann–Whitney ;
10. fichier CSV malformé et classeur XLSX avec accents et cellules vides.

Chaque fixture doit inclure une description, une sortie de référence R, une sortie SPSS si la procédure existe dans l'édition utilisée, et un résultat ARSNH. Les fichiers de référence ne doivent jamais être calculés à partir du résultat ARSNH.

## 6. Exécution R

Utiliser les fonctions officielles adaptées : stats::t.test, stats::oneway.test, stats::fisher.test, stats::chisq.test, stats::cor.test et stats::glm. Archiver la syntaxe exacte, les données utilisées et sessionInfo(). Documenter les options (alternative, exact, correct, var.equal, na.action, contrasts, etc.) au lieu de supposer qu'elles sont identiques par défaut.

Documentation :
- R stats : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/00Index.html
- t.test : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/t.test.html
- oneway.test : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/oneway.test.html
- fisher.test : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html
- glm : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/glm.html

## 7. Exécution IBM SPSS

La syntaxe SPSS doit être exécutée dans une installation réelle et identifiée (version, édition, modules/licences). Archiver le fichier .sps, le journal de sortie, les tableaux exportés et les avertissements. Ne pas considérer une syntaxe rédigée mais non exécutée comme une validation SPSS. Lorsqu'une procédure n'est pas disponible dans l'édition testée, inscrire « non exécuté — fonctionnalité/licence indisponible » et ne pas fabriquer de résultat de référence.

Documentation officielle : https://www.ibm.com/docs/en/spss-statistics

## 8. Critères de sortie

Le laboratoire ne peut être présenté comme comparé à R et SPSS que si :
- chaque méthode annoncée possède au moins un cas nominal et un cas limite ;
- les références R sont exécutées et archivées ;
- les procédures SPSS annoncées comme comparées ont réellement été exécutées ;
- toutes les divergences sont expliquées et résolues ou documentées ;
- les imports/exports sont ouverts et contrôlés, pas seulement générés ;
- les résultats de tests sont reproductibles à partir des fixtures ;
- les limites connues sont visibles dans l'interface et la documentation.

Une validation interne réussie n'est pas une certification, une accréditation, ni une équivalence complète avec SPSS/RStudio. Toute communication externe doit employer une formulation proportionnée aux preuves disponibles.

## 9. Références méthodologiques générales
- NIST/SEMATECH e-Handbook of Statistical Methods : https://www.itl.nist.gov/div898/handbook/
- American Statistical Association, Statement on p-values : https://www.amstat.org/asa/files/pdfs/P-ValueStatement.pdf
- Documentation officielle R : liens des sections 6 ci-dessus.
- Documentation IBM SPSS Statistics : https://www.ibm.com/docs/en/spss-statistics
