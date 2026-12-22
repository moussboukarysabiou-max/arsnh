# Références méthodologiques et documentaires — Laboratoire ARSNH

Date de constitution : 22 décembre 2026.

Ce document recense des sources primaires ou institutionnelles à consulter pour spécifier et contrôler les méthodes. Une référence documentaire ne constitue pas, à elle seule, une preuve que l'implémentation ARSNH lui est conforme. Chaque comparaison doit conserver la version de la source, la version du logiciel, les options et les jeux de données.

## 1. Documentation officielle de R

R Core Team, *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing.  
https://www.R-project.org/

Pages de référence du paquet officiel `stats` :

- `t.test` — tests t, dont Welch : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/t.test.html
- `oneway.test` — test de Welch pour plusieurs groupes : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/oneway.test.html
- `wilcox.test` — Wilcoxon/Mann–Whitney, gestion des ex æquo et calcul exact : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/wilcox.test.html
- `kruskal.test` — test de Kruskal–Wallis : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/kruskal.test.html
- `fisher.test` — test exact de Fisher : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html
- `chisq.test` — test du khi-deux et résidus : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/chisq.test.html
- `cor.test` — corrélations de Pearson, Kendall et Spearman : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/cor.test.html
- `lm` — modèles linéaires : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/lm.html
- `glm` — modèles linéaires généralisés, dont la régression logistique : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/glm.html
- `p.adjust` — correction de multiplicité : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html

**Règle de comparaison :** les fonctions de R sont des implémentations de référence documentées, pas une vérité absolue indépendante de leurs options. Il faut aligner méthode exacte/asymptotique, correction de continuité, alternative, gestion des ex æquo, données manquantes, contrastes et définition des intervalles de confiance.

## 2. Documentation officielle IBM SPSS Statistics

IBM, documentation produit *IBM SPSS Statistics*.  
https://www.ibm.com/docs/en/spss-statistics

Référence des commandes et de leur syntaxe : consulter la documentation correspondant exactement à la version installée, puis archiver les commandes exécutées et le fichier de sortie `.spv`.

La syntaxe préparatoire de `tests/spss/validation-comparative.sps` n'a pas été exécutée dans IBM SPSS. Les options et la disponibilité de certaines statistiques (notamment Fisher exact selon procédure/version) doivent être vérifiées sur l'installation cible avant de comparer les sorties.

## 3. Références méthodologiques institutionnelles

- NIST/SEMATECH, *e-Handbook of Statistical Methods* : https://www.itl.nist.gov/div898/handbook/
  Référence de méthode pour l'analyse exploratoire, les distributions, les tests, la régression et les diagnostics. Les hypothèses doivent être examinées en fonction du modèle et du plan d'étude.
- American Statistical Association, *Statement on Statistical Significance and P-Values* (2016) : https://www.amstat.org/asa/files/pdfs/P-ValueStatement.pdf
  Rappelle qu'une valeur p ne mesure ni la taille ni l'importance d'un effet et ne doit pas être interprétée isolément.

## 4. Références d'ingénierie logicielle utilisées par les tests

- Playwright, documentation officielle : https://playwright.dev/docs/intro
- WebR, documentation officielle : https://docs.r-wasm.org/webr/latest/

Ces documentations décrivent les outils de test navigateur et d'exécution de R dans le navigateur. Elles ne certifient pas la justesse statistique du laboratoire.

## 5. Traçabilité minimale exigée pour chaque comparaison

Archiver systématiquement :
1. le commit exact du laboratoire et les fichiers de tests ;
2. le jeu de données source, son empreinte SHA-256 et les règles de codage ;
3. les versions de R, des paquets, de SPSS et du système d'exploitation ;
4. les commandes exécutées et toutes les options ;
5. les effectifs inclus/exclus, les données manquantes et les avertissements ;
6. les valeurs non arrondies, les tolérances fixées avant l'analyse et les écarts ;
7. les sorties brutes R/SPSS et le rapport de comparaison.

Ne pas transformer une réussite de CI, une référence documentaire ou une syntaxe préparatoire en déclaration de certification. Une validation comparative doit être limitée aux méthodes, jeux de données, options et versions effectivement testés.
