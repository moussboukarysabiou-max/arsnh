# Protocole de validation statistique — socle ARSNH

**Version : 1.0 — 22 décembre 2026**  
**Objet :** définir une procédure reproductible, auditable et prudente pour valider les calculs du Laboratoire de données ARSNH.

## 1. Principes non négociables

1. Une méthode n'est validée que dans le périmètre exact des jeux, options, sorties et versions testés.
2. Les références sont recalculées par un moteur indépendant (R base/stats dans le pipeline actuel). Une constante copiée dans deux tests ne constitue pas une validation indépendante.
3. Les jeux d'essai sont déterministes, synthétiques, versionnés et sans données personnelles.
4. Comparer les valeurs non arrondies. Les tolérances sont définies avant l'exécution et ne doivent pas être élargies pour masquer un écart.
5. Comparer aussi les effectifs analysés, exclusions, avertissements, erreurs, degrés de liberté, intervalles et conventions, pas seulement la valeur p.
6. Une sortie plausible n'est pas une preuve de validité si les hypothèses, les données ou le modèle ne sont pas adaptés.
7. Les résultats de tests unitaires, les comparaisons R et les comparaisons SPSS sont trois niveaux de preuve distincts.
8. Aucun message « certifié SPSS/RStudio » ou « équivalence complète » sans audit exhaustif et attestation appropriée.

## 2. Niveaux de preuve

| Niveau | Désignation | Exigence |
|---|---|---|
| L0 | Non vérifié | Aucun test reproductible disponible |
| L1 | Test interne | Tests unitaires, cas limites et erreurs contrôlées |
| L2 | Comparaison indépendante R | Même jeu, même codage, mêmes options, sorties numériques comparées à R |
| L3 | Comparaison indépendante SPSS | Sorties SPSS réellement exécutées et archivées, configuration alignée |
| L4 | Audit externe | Évaluation indépendante documentée par un tiers compétent |

Une méthode peut avoir plusieurs sous-sorties à des niveaux différents. Le niveau le plus élevé ne s'applique pas automatiquement à toute la méthode.

## 3. Contrat d'une méthode statistique

Chaque méthode doit posséder une fiche de spécification contenant :

- identifiant stable et version ;
- question scientifique / estimand ;
- type de variables et unités ;
- population analytique et règles d'inclusion ;
- hypothèses statistiques et conditions d'application ;
- méthode exacte ou asymptotique ;
- convention des tests bilatéraux/unilatéraux ;
- correction de continuité et traitement des ex æquo ;
- stratégie de données manquantes ;
- formule des statistiques, degrés de liberté, erreurs-types et IC ;
- interprétation, avertissements et conditions de refus ;
- références R et, si disponible, SPSS ;
- jeux de test, tolérances et niveau de preuve.

## 4. Batterie minimale des jeux synthétiques

Chaque famille de méthodes doit être éprouvée sur des cas adaptés parmi les suivants :

1. cas nominal équilibré ;
2. effectifs faibles et groupes déséquilibrés ;
3. valeurs manquantes selon chaque règle prise en charge ;
4. ex æquo et distributions discrètes ;
5. variable constante / variance nulle ;
6. valeurs extrêmes et observations influentes ;
7. données parfaitement séparées ou quasi séparées en logistique ;
8. matrice singulière ou colinéarité ;
9. tableau avec effectifs attendus faibles ou nuls ;
10. entrée mal formée, infinie, non numérique ou hors limites.

Les jeux synthétiques doivent préciser leurs observations exactes, leur codage, les valeurs manquantes et leur empreinte SHA-256. Les cas impossibles ou non pertinents pour une méthode doivent être justifiés.

## 5. Comparaison numérique

Pour chaque sortie comparée, archiver :

- valeur R non arrondie ;
- valeur ARSNH non arrondie ;
- différence absolue et relative ;
- tolérance fixée à l'avance ;
- statut PASS/FAIL ;
- effectif et degrés de liberté ;
- avertissements ou divergences de convention.

Tolérances initiales proposées, à confirmer par famille de calcul et stabilité numérique :
- coefficients, statistiques et probabilités : tolérance absolue de 1e-8 pour les cas bien conditionnés ;
- algorithmes itératifs (régression logistique) : 1e-6 sur les coefficients, sous réserve de convergence et de paramétrisation identiques ;
- valeurs p proches de 0 ou 1 : comparer les valeurs non arrondies avec tolérance adaptée à la précision numérique et contrôler la méthode exacte/asymptotique.

Ces seuils ne sont pas universels. Les méthodes sensibles au conditionnement, aux approximations ou aux versions doivent définir une tolérance justifiée et documentée.

## 6. Protocole spécifique de validation croisée

La comparaison doit vérifier, dans cet ordre :

1. mêmes observations et même ordre des lignes ;
2. même codage de la variable cible et mêmes prédicteurs ;
3. affectation identique des observations aux plis ;
4. indices d'apprentissage et de test identiques ;
5. coefficients de chaque modèle de pli ;
6. prédiction hors pli pour chaque observation, avec identifiant stable ;
7. métriques agrégées calculées à partir des mêmes prédictions ;
8. seuil de classification, gestion des égalités et définition des métriques ;
9. échec explicite en cas de pli sans classe ou de non-convergence.

Comparer uniquement AUC et Brier est insuffisant : deux ensembles de prédictions différents peuvent produire des métriques proches. Les prédictions individuelles doivent être comparées en premier.

## 7. Contrôles de qualité des données et sécurité

- Rejeter les dimensions ou tailles dépassant les limites publiées.
- Distinguer valeur manquante, zéro, chaîne vide et valeur non numérique.
- Ne jamais convertir silencieusement une donnée invalide en zéro.
- Préserver les identifiants et l'ordre des observations.
- Neutraliser les injections HTML/JavaScript et les formules de tableur dans les exports.
- Documenter les encodages, séparateurs, décimales et formats de date.
- Tester les doublons et la cohérence des noms de variables.
- Vérifier les exports en les rouvrant et en inspectant leur contenu interne.

## 8. Gouvernance CI et artefacts

À chaque commit affectant le laboratoire :
- exécuter les références R et les assertions JavaScript ;
- exécuter les tests navigateur sur Chromium ;
- conserver les versions exactes de Node, R, Playwright et WebR ;
- archiver les jeux synthétiques, sorties de référence, rapports et journaux ;
- associer chaque résultat à un SHA Git ;
- bloquer la promotion si une assertion échoue ;
- ne jamais remplacer un test échoué par une désactivation sans ticket d'écart et statut « non validé ».

Le pipeline actuel exécute R base/stats et JavaScript. L'exécution SPSS n'est pas intégrée et n'est pas revendiquée.

## 9. Sources officielles de référence

- R Core Team, environnement R : https://www.r-project.org/
- R `t.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/t.test.html
- R `oneway.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/oneway.test.html
- R `wilcox.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/wilcox.test.html
- R `kruskal.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/kruskal.test.html
- R `fisher.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html
- R `chisq.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/chisq.test.html
- R `cor.test` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/cor.test.html
- R `lm` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/lm.html
- R `glm` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/glm.html
- R `p.adjust` : https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html
- IBM SPSS Statistics documentation : https://www.ibm.com/docs/en/spss-statistics
- NIST/SEMATECH e-Handbook : https://www.itl.nist.gov/div898/handbook/
- ASA, Statement on Statistical Significance and P-Values : https://www.amstat.org/asa/files/pdfs/P-ValueStatement.pdf
- Playwright : https://playwright.dev/docs/intro
- WebR : https://docs.r-wasm.org/webr/latest/

## 10. Décision de validation

Une méthode ne peut être marquée « comparée R » que si les données, conventions, options et sorties correspondantes sont alignées et testées. Une méthode ne peut être marquée « comparée SPSS » qu'après exécution réelle et archivage des sorties SPSS. Les statuts doivent rester granulaires et refléter les preuves disponibles, jamais les objectifs visés.
