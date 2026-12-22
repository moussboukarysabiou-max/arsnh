* ARSNH — protocole comparatif SPSS / R / JavaScript.
* Version 1.1 — fixtures alignées sur tests/references-statistiques.R.
* STATUT : syntaxe préparatoire ; NON EXECUTEE dans IBM SPSS Statistics.
* Ne pas marquer SPSS validé avant exécution réelle et archivage du .spv.
* Paramètres communs : tests bilatéraux, alpha=.05, IC=95 %, cas complets.
SET PRINTBACK=ON.

* 1. Welch indépendant : exactement x=c(2,4,5,7,8), y=c(1,2,2,3).
DATA LIST FREE /groupe score.
BEGIN DATA
1 2
1 4
1 5
1 7
1 8
2 1
2 2
2 2
2 3
END DATA.
T-TEST GROUPS=groupe(1 2) /VARIABLES=score /CRITERIA=CI(.95).
* Comparer la ligne « variances non supposées égales » à stats::t.test(var.equal=FALSE).

* 2. ANOVA de Welch et Brown-Forsythe : mêmes trois groupes R.
DATA LIST FREE /groupe score.
BEGIN DATA
1 2
1 4
1 5
1 7
1 8
2 1
2 2
2 2
2 3
3 6
3 8
3 9
3 12
3 13
3 14
END DATA.
ONEWAY score BY groupe
 /STATISTICS DESCRIPTIVES HOMOGENEITY WELCH
 /MISSING ANALYSIS.
* Brown-Forsythe R est ANOVA classique sur |score - médiane du groupe|.
* Créer cette variable transformée par groupe avant comparaison SPSS.

* 3. Mann-Whitney et Kruskal-Wallis : mêmes valeurs que la fixture R.
DATA LIST FREE /groupe score.
BEGIN DATA
1 1
1 2
1 2
1 3
2 2
2 3
2 4
2 4
3 5
3 6
3 6
3 7
END DATA.
NPAR TESTS
 /K-W=score BY groupe(1 3)
 /M-W=score BY groupe(1 2)
 /MISSING ANALYSIS.

* 4. Fisher exact bilatéral : fixture R matrix(c(1,9,11,3), nrow=2).
DATA LIST FREE /exposition issue frequence.
BEGIN DATA
0 0 1
0 1 9
1 0 11
1 1 3
END DATA.
WEIGHT BY frequence.
CROSSTABS
 /TABLES=exposition BY issue
 /STATISTICS=CHISQ PHI KAPPA
 /CELLS=COUNT EXPECTED ROW COLUMN.
WEIGHT OFF.
* Archiver séparément la valeur Fisher bilatérale et le khi-deux Pearson.
* Disponibilité du calcul exact selon édition/licence SPSS et options Exact Tests.

* 5. Tableau de contingence 2x3 : fixture R tab_ch.
DATA LIST FREE /ligne colonne frequence.
BEGIN DATA
1 1 10
1 2 20
1 3 30
2 1 40
2 2 15
2 3 25
END DATA.
WEIGHT BY frequence.
CROSSTABS
 /TABLES=ligne BY colonne
 /STATISTICS=CHISQ PHI
 /CELLS=COUNT EXPECTED ROW COLUMN.
WEIGHT OFF.
* Comparer chi2, p asymptotique, effectifs attendus, résidus standardisés ajustés.
* V de Cramer : vérifier la définition et le dénominateur identiques.

* 6. Pearson et Spearman : fixture R x=1:4, y=2*x.
DATA LIST FREE /x y.
BEGIN DATA
1 2
2 4
3 6
4 8
END DATA.
CORRELATIONS /VARIABLES=x y /PRINT=TWOTAIL /MISSING=PAIRWISE.
NONPAR CORR /VARIABLES=x y /PRINT=SPEARMAN TWOTAIL /MISSING=PAIRWISE.

* 7. Régression linéaire simple : fixture R.
DATA LIST FREE /x y.
BEGIN DATA
1 2
2 4
3 5
4 4
5 5
6 7
END DATA.
REGRESSION
 /DEPENDENT y
 /METHOD=ENTER x
 /STATISTICS COEFF OUTS R ANOVA CI(95)
 /RESIDUALS DURBIN.

* 8. Diagnostics OLS multiples : mêmes données de référence R dx1, dx2, dy.
DATA LIST FREE /dx1 dx2 dy.
BEGIN DATA
-3 2 4
-2 1 3
-1 3 5
0 2 4
1 5 7
2 4 6
3 6 8
4 5 7
5 8 11
6 7 9
7 9 12
8 10 13
END DATA.
REGRESSION
 /DEPENDENT dy
 /METHOD=ENTER dx1 dx2
 /STATISTICS COEFF R ANOVA COLLIN TOL
 /SAVE PRED RESID LEVER COOK SRESID
 /RESIDUALS DURBIN.
* Calculer Breusch-Pagan sur résidus² régressés sur dx1 et dx2.
* Contrôler la convention de résidus studentisés (interne/externe) avant comparaison.

* 9. Régression logistique : exactement le jeu R (5 niveaux de x, 8 sujets/niveau).
DATA LIST FREE /x evenement.
BEGIN DATA
-2 1
-2 0
-2 0
-2 0
-2 0
-2 0
-2 0
-2 0
-1 1
-1 1
-1 0
-1 0
-1 0
-1 0
-1 0
-1 0
0 1
0 1
0 1
0 1
0 0
0 0
0 0
0 0
1 1
1 1
1 1
1 1
1 1
1 1
1 0
1 0
2 1
2 1
2 1
2 1
2 1
2 1
2 1
2 0
END DATA.
LOGISTIC REGRESSION VARIABLES evenement
 /METHOD=ENTER x
 /PRINT=CI(95) GOODFIT
 /CRITERIA=PIN(.05) POUT(.10) ITERATE(100) CUT(.5).

* 10. Kappa : fixture R matrix(c(1,1,1,1), nrow=2, byrow=TRUE).
DATA LIST FREE /mere enfant frequence.
BEGIN DATA
1 1 1
1 2 1
2 1 1
2 2 1
END DATA.
WEIGHT BY frequence.
CROSSTABS /TABLES=mere BY enfant /STATISTICS=KAPPA /CELLS=COUNT ROW COLUMN.
WEIGHT OFF.

* 11. Validation croisée logistique à 5 plis.
* NON COMPARÉE SPSS dans ce script : les plis, les modèles d'entraînement,
* les prédictions hors pli et le calcul des métriques doivent être reproduits
* avec une procédure documentée (macro/extension) et vérifiés observation par observation.

* Fiche de preuve obligatoire à joindre à la sortie .spv :
* version/build SPSS, OS, licence/modules, syntaxe exacte, hash des fixtures,
* N analysé, exclusions, options, estimations non arrondies, warnings,
* date d'exécution et personne ayant exécuté le protocole.
* Fin : aucune conclusion de comparaison SPSS avant revue des sorties réelles.
