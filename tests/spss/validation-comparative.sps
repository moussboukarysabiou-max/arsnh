* ARSNH - protocole comparatif SPSS.
* STATUT : syntaxe préparatoire, NON EXECUTEE dans SPSS.
* Comparer les sorties avec les fixtures R/JavaScript correspondantes.
* Consigner version SPSS, plateforme, options, N analysé et valeurs non arrondies.
* Ne pas comparer des tests/options différents (correction de continuité, exactitude, IC).

SET PRINTBACK=ON MPRINT=ON.
SHOW VERSION.

* ------------------------------------------------------------------.
* 1. Welch t : deux groupes indépendants.
* Remplacer les valeurs ci-dessous par les observations exactes de la fixture R.
DATA LIST FREE / groupe score.
BEGIN DATA
1 12
1 14
1 13
1 15
1 11
2 17
2 18
2 16
2 20
2 19
END DATA.
DATASET NAME ARSNH_WELCH.
T-TEST GROUPS=groupe(1 2)
 /VARIABLES=score
 /CRITERIA=CI(.95).

* SPSS T-TEST produit le test de Levene et la ligne variances non égales.
* Comparer la ligne "Equal variances not assumed" au Welch R/JS.
* ------------------------------------------------------------------.

* 2. ANOVA de Welch : trois groupes.
DATA LIST FREE / groupe score.
BEGIN DATA
1 10
1 11
1 9
1 12
2 14
2 15
2 13
2 19
3 20
3 21
3 22
3 18
END DATA.
DATASET NAME ARSNH_WELCH_ANOVA.
ONEWAY score BY groupe
 /STATISTICS DESCRIPTIVES HOMOGENEITY WELCH
 /MISSING ANALYSIS.

* 3. Kruskal-Wallis et Mann-Whitney.
DATA LIST FREE / groupe score.
BEGIN DATA
1 2
1 3
1 3
1 4
2 5
2 6
2 6
2 7
3 8
3 9
3 9
3 10
END DATA.
DATASET NAME ARSNH_NONPARAM.
NPAR TESTS
 /K-W=score BY groupe(1 3)
 /M-W=score BY groupe(1 2)
 /MISSING ANALYSIS.

* 4. Tableau 2x2, khi-deux et Fisher exact.
DATA LIST FREE / exposition issue frequence.
BEGIN DATA
0 0 1
0 1 9
1 0 11
1 1 3
END DATA.
DATASET NAME ARSNH_TABLE_2X2.
WEIGHT BY frequence.
CROSSTABS
 /TABLES=exposition BY issue
 /STATISTICS=CHISQ PHI KAPPA
 /CELLS=COUNT EXPECTED ROW COLUMN
 /COUNT ROUND CELL.
WEIGHT OFF.
* Vérifier dans la sortie la disponibilité et l'option exacte de Fisher.
* Ne pas confondre p asymptotique du khi-deux et p exact bilatéral.

* 5. Corrélations de Pearson et Spearman.
DATA LIST FREE /x y.
BEGIN DATA
1 2
2 4
3 6
4 8
5 10
END DATA.
DATASET NAME ARSNH_CORRELATIONS.
CORRELATIONS
 /VARIABLES=x y
 /PRINT=TWOTAIL
 /MISSING=PAIRWISE.
NONPAR CORR
 /VARIABLES=x y
 /PRINT=SPEARMAN TWOTAIL
 /MISSING=PAIRWISE.

* 6. Régression linéaire.
DATA LIST FREE /x y.
BEGIN DATA
1 2
2 4
3 5
4 4
5 5
6 7
END DATA.
DATASET NAME ARSNH_OLS.
REGRESSION
 /DEPENDENT y
 /METHOD=ENTER x
 /STATISTICS COEFF OUTS R ANOVA CI(95)
 /RESIDUALS DURBIN.

* 7. Régression logistique binaire.
DATA LIST FREE /x evenement.
BEGIN DATA
-2 0
-2 0
-2 0
-2 1
-1 0
-1 0
-1 1
-1 1
0 0
0 0
0 1
0 1
1 0
1 1
1 1
1 1
2 1
2 1
2 1
2 1
END DATA.
DATASET NAME ARSNH_LOGISTIC.
LOGISTIC REGRESSION VARIABLES evenement
 /METHOD=ENTER x
 /PRINT=CI(95) GOODFIT
 /CRITERIA=PIN(.05) POUT(.10) ITERATE(100) CUT(.5).

* 8. Accord catégoriel / Kappa.
DATA LIST FREE /mere enfant.
BEGIN DATA
1 1
1 2
2 1
2 2
1 1
2 2
END DATA.
DATASET NAME ARSNH_KAPPA.
CROSSTABS
 /TABLES=mere BY enfant
 /STATISTICS=KAPPA
 /CELLS=COUNT ROW COLUMN.

* Fin du protocole. Archiver les tableaux de sortie SPSS et le fichier .spv.
* La comparaison n'est recevable qu'après alignement exact des données,
* du codage, des valeurs manquantes, des options et des conventions.
