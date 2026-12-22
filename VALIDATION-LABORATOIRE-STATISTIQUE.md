# Dossier de validation du Laboratoire de données ARSNH

**Version :** 0.6 — 22 décembre 2026  
**Périmètre :** laboratoire-donnees.html, tests automatisés JavaScript/R et parcours navigateur.

## 1. Objet et statut

Ce dossier décrit les preuves automatisées disponibles et les limites de la validation. Il ne constitue ni une certification officielle IBM SPSS/Posit, ni une attestation d'équivalence fonctionnelle complète.

**Statut actuel : validation technique partielle.** Le workflow R–JavaScript, le workflow navigateur et le déploiement Pages ont réussi sur le commit `cace38385cb1b5a0b4a1d00be8986fec6272bd35`. Le journal CI confirme R 4.4.3 et **452 assertions JavaScript réussies**. Cette preuve ne vaut pas validation exhaustive ni certification SPSS.

## 2. Environnement de référence automatisé

Le workflow GitHub Actions `.github/workflows/validation-statistique.yml` installe Node.js 20 et R 4.4. Il exécute :
- `Rscript tests/references-statistiques.R` : calculs de référence indépendants avec R base/stats ;
- `node tests/validation-statistique.cjs` : assertions JavaScript contre des valeurs de référence et tests de robustesse.

Le workflow navigateur `.github/workflows/tests-navigateur.yml` exécute Playwright/Chromium et vérifie les principaux parcours UI, import/export, analyses et l'initialisation WebR.

## 3. Méthodes couvertes par les références numériques

| Domaine | Méthodes / sorties | Preuve actuellement présente |
|---|---|---|
| Descriptif | moyenne, médiane, écart-type, quantiles | assertions JS |
| Distributions | lois t, F, khi-deux ; quantile t | références R et assertions JS |
| Comparaison de groupes | t de Welch, ANOVA de Welch, Brown–Forsythe, Mann–Whitney avec ex æquo, Kruskal–Wallis avec ex æquo | valeurs de référence R exportées en JSON et assertions JS comparatives |
| Tableaux croisés | Fisher exact 2×2, khi-deux de Pearson, effectifs attendus, V de Cramér, résidus ajustés | références R et assertions JS comparatives pour khi-deux, V, attendus et résidus ; Fisher R |
| Corrélations | Pearson, Spearman | références R et assertions JS ; la couverture des cas avec ex æquo doit encore être étendue |
| Régression linéaire | coefficients, R², F et p globale, erreurs-types et IC | références R et assertions JS |
| Diagnostics linéaires | Durbin–Watson, levier, distance de Cook, résidus studentisés, VIF, Breusch–Pagan | assertions JS sur jeu contrôlé |
| Régression logistique | pente, OR, erreur-type, IC, rapport de vraisemblance, p globale | références R et assertions JS |
| Diagnostics logistiques | AUC apparente, Brier, sensibilité, spécificité, exactitude, matrice de confusion, calibration | assertions JS sur jeu contrôlé |
| Validation croisée | CV stratifiée à 5 plis, prédictions hors pli et métriques | assertions JS |
| Concordance mère-enfant | Spearman, accord observé, kappa | références R et assertions JS pour accord observé/kappa ; éligibilité et exclusions testées séparément |
| Import / sécurité | CSV, normalisation, limites de taille, neutralisation de formules et XSS | tests JS et navigateur |
| Visualisations / exports | histogramme, boxplot, Q-Q, CSV, XLSX, DOCX, PNG | tests Chromium ; CSV : structure, séparateurs, 61 lignes et 27 colonnes ; XLSX : conteneur ZIP, XML, feuilles attendues, dimensions et 61 lignes ; DOCX : conteneur ZIP, document.xml et corps ; PNG : signature et IHDR ; intégrité ZIP testée |

Cette table est une cartographie des tests existants, pas une déclaration que chaque option est équivalente à SPSS/R sur tous les jeux de données.

## 4. Limites à lever avant une validation comparative exhaustive

1. **Comparaison SPSS non exécutée dans le pipeline actuel.** Aucun exécutable IBM SPSS Statistics n'est installé dans le workflow observé. Les sorties SPSS doivent être obtenues sur une installation autorisée, avec version, syntaxe, options et données archivées.
2. **Couverture de référence inégale.** Certaines fonctions ont des assertions de robustesse mais pas encore de comparaison complète des coefficients, erreurs-types, degrés de liberté, intervalles de confiance et valeurs p avec R.
3. **Hypothèses et avertissements.** Il faut vérifier systématiquement les cas de données insuffisantes, valeurs constantes, singularité, séparation logistique, petits effectifs, cellules attendues faibles, valeurs manquantes et multiplicité.
4. **Exports.** Les tests Chromium inspectent désormais la structure des fichiers téléchargés : dimensions et nombre de lignes du XLSX, feuilles attendues, structure du DOCX, signatures PNG et structure CSV. La vérification sémantique exhaustive des valeurs exportées (notamment cellules, formules et correspondance exacte avec les résultats affichés) reste à compléter.
5. **Performance et limites.** Les plafonds d'importation sont testés ; les performances sur des fichiers proches des plafonds et sur des navigateurs/appareils variés restent à mesurer.
6. **WebR.** Le test navigateur vérifie l'initialisation, la synchronisation, l'exécution d'un calcul R simple et un graphique ; il ne prouve pas l'équivalence de toutes les analyses du laboratoire avec WebR.

## 5. Protocole de validation à appliquer à chaque méthode

Pour chaque méthode statistique :
1. Définir l'estimand, le type de variable, les hypothèses, les règles d'exclusion et le traitement des données manquantes.
2. Constituer des jeux de données déterministes : cas nominal, petit effectif, ex æquo, valeurs manquantes, valeurs extrêmes, variance nulle, données déséquilibrées et cas invalides.
3. Calculer les références indépendantes sous R (et SPSS lorsque disponible) en explicitant les options exactes.
4. Comparer les statistiques, degrés de liberté, erreurs-types, intervalles de confiance, valeurs p et effectifs analysés, avec tolérances numériques définies à l'avance.
5. Contrôler les avertissements, messages d'erreur et décisions de refus ; une sortie numérique plausible ne suffit pas si les hypothèses ne sont pas satisfaites.
6. Vérifier le parcours interface, les tableaux, graphiques et exports.
7. Archiver les versions du code, les données synthétiques, les scripts, les sorties de référence et les journaux CI.

Les écarts dus à des conventions différentes (correction de continuité, méthode exacte/asymptotique, quantile, gestion des ex æquo, IC de Wald/profile, options de données manquantes) doivent être identifiés, pas masqués par une tolérance trop large.

## 6. Critères de décision

- **Validé par tests unitaires :** tests internes réussis, sans prétendre à une comparaison indépendante exhaustive.
- **Validé comparativement R :** mêmes données et mêmes conventions, sorties comparées à R avec tolérances documentées.
- **Validé comparativement SPSS :** sorties SPSS réelles archivées et comparées sur la même configuration.
- **Non validé / à corriger :** échec, résultat non reproductible ou preuve manquante.
- **Certification officielle :** uniquement si un organisme compétent délivre une certification explicite ; les tests internes ARSNH ne la remplacent pas.

## 7. Résultats CI observés

Sur le commit `a15d53822af9a04ca02d2d984a010bbe3d8c1ecf`, les exécutions consultées le 22 décembre 2026 indiquaient :
- workflow de validation statistique R–JavaScript : réussite, y compris les diagnostics OLS comparés à R ;
- workflow de tests navigateur : réussite ;
- déploiement statique : réussite ;
- construction et déploiement GitHub Pages : réussite.

Ces résultats attestent que les scénarios automatisés configurés ont réussi sur ce commit. Ils ne couvrent pas les limites listées ci-dessus.

## 8. Références techniques

- R Core Team. *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing. https://www.R-project.org/
- R documentation : `stats::t.test`, `stats::oneway.test`, `stats::wilcox.test`, `stats::kruskal.test`, `stats::fisher.test`, `stats::lm`, `stats::glm`.
- Playwright documentation : https://playwright.dev/
- IBM SPSS Statistics documentation : https://www.ibm.com/docs/en/spss-statistics
- WebR documentation : https://docs.r-wasm.org/webr/latest/

---
**Règle de gouvernance :** ne jamais afficher « certifié SPSS/RStudio » ni « équivalence complète » sans preuves comparatives exhaustives et, pour une certification formelle, une attestation externe valide.


## Complément — diagnostics logistiques (22 décembre 2026)

Les diagnostics apparents de la régression logistique (AUC, Brier, sensibilité, spécificité, exactitude et premier groupe de calibration) sont désormais comparés à des références calculées sous R sur un jeu sans observation exactement au seuil 0,50. Le workflow de validation a réussi sur le commit `9d3773c18b823f1b634edfacc93556467bdd125b`.

La validation croisée stratifiée à cinq plis reste testée en interne (affectation, couverture des observations, bornes des probabilités et métriques finies). En revanche, la comparaison numérique de ses métriques hors pli à R a été temporairement isolée après une divergence importante entre les deux implémentations. Elle n'est donc pas déclarée validée comparativement. Les références R de CV sont conservées comme piste d'investigation, mais ne constituent pas une preuve de concordance.

Le dernier succès CI ne valide pas la calibration complète, la robustesse aux séparations, ni toutes les variantes de modèles logistiques. Ces points restent ouverts.


## 9. Mise à jour de preuve — commit 777a4fbb (22 décembre 2026)

Le workflow `Validation statistique ARSNH` a réussi sur le commit `777a4fbb5ff8c394605a67507e26255fe0654362`. Le journal de l'étape JavaScript indique explicitement **327 assertions de référence réussies**. Le script R a également terminé avec succès sous R 4.4.3. Le workflow navigateur et les déploiements associés ont terminé avec succès sur ce commit.

### Validation croisée logistique : progrès précis

Le banc de test compare désormais les coefficients (intercept et pente) des cinq modèles entraînés dans les cinq plis, entre R `glm(..., family=binomial())` et l'implémentation JavaScript. Les assertions correspondantes font partie des 327 assertions qui ont réussi.

**Limite maintenue :** cette comparaison de coefficients ne valide pas encore les probabilités prédites hors pli observation par observation, ni les métriques agrégées hors pli (AUC, Brier, sensibilité, spécificité). Ces résultats restent non validés comparativement. La réussite actuelle ne doit donc pas être interprétée comme une validation complète de la CV.

### Traçabilité de l'exécution

- Commit testé : `777a4fbb5ff8c394605a67507e26255fe0654362`
- Workflow statistique : https://github.com/moussboukarysabou-max/arsnh/actions/runs/51060458806
- Environnement observé : Node.js 20 ; R 4.4.3 installé par le runner.
- Résultat : 327 assertions réussies ; étape R réussie ; étape JavaScript réussie.
- Workflow navigateur : https://github.com/moussboukarysabou-max/arsnh/actions/runs/51060458973 — succès.
- Déploiement statique : https://github.com/moussboukarysabou-max/arsnh/actions/runs/51060458830 — succès.
- GitHub Pages : https://github.com/moussboukarysabou-max/arsnh/actions/runs/51060456043 — succès.

Ces résultats démontrent la réussite des scénarios effectivement exécutés, pas une certification externe ni une équivalence exhaustive avec SPSS/RStudio.


## 10. Révision du protocole SPSS — 22 décembre 2026

Le script `tests/spss/validation-comparative.sps` a été révisé (v1.1) pour rapprocher les jeux de données SPSS des fixtures recalculées par R dans `tests/references-statistiques.R`. Les sections couvrent Welch, ANOVA de Welch, tests de rang, tableaux croisés, corrélations, OLS, diagnostics OLS, logistique et Kappa.

**Statut inchangé : SPSS non exécuté.** Le script est un protocole préparatoire, pas une preuve de concordance. Certaines procédures/indicateurs peuvent dépendre de la version, de l'édition ou des modules licenciés d'IBM SPSS Statistics. La validation exige l'exécution réelle, le contrôle de la syntaxe dans l'installation cible, l'archivage du fichier `.spv`, les sorties non arrondies et l'alignement des conventions.

La validation croisée logistique à cinq plis n'est pas déclarée comparée à SPSS. Le protocole demande explicitement de comparer les prédictions hors pli par observation avant les métriques globales.

### État des workflows observés

Sur le commit `1c685f400bd3002955fb037cc8d89881a3672d87`, le 22 décembre 2026 :
- validation statistique R/JavaScript : succès ; les journaux indiquent **411 assertions** réussies ;
- tests navigateur Chromium : succès ;
- déploiement statique : succès ;
- GitHub Pages : succès.

Ce résultat porte sur les tests effectivement configurés. Il ne transforme pas les méthodes non couvertes en méthodes validées et ne certifie pas une équivalence complète avec SPSS/RStudio.


## 11. Mise à jour de preuve — commit a8546be (22 décembre 2026)

Le workflow « Validation statistique ARSNH » a réussi sur le commit `a8546be922dd39c127d4c50b1839fe80255f2177` (run GitHub Actions `51071948617`). Le journal confirme R 4.4.3, l'exécution réussie de `tests/references-statistiques.R`, puis **411 assertions de référence réussies** dans `tests/validation-statistique.cjs`.

### Validation croisée logistique R–JavaScript

Le test compare maintenant, sur le jeu synthétique défini dans le script R :
- les coefficients intercept/pente de chacun des cinq modèles de pli ;
- l'affectation de chaque observation à son pli ;
- les probabilités prédites hors pli, observation par observation ;
- l'AUC, le score de Brier, la sensibilité et la spécificité hors pli.

Les références de prédiction sont générées indépendamment par `glm(..., family=binomial())` dans R, puis comparées à la sortie JavaScript avec des tolérances explicites. Ces assertions ont réussi dans le run cité. La validation comparative de cette CV est donc acquise **pour ce jeu synthétique et ces conventions précises**, et non pour toutes les configurations de données ou tous les modèles.

Le workflow navigateur Chromium (`51071949995`) et le déploiement Pages (`51071948611`) ont également terminé avec succès sur le même commit.

**Limites inchangées :** aucune exécution réelle IBM SPSS Statistics ni sortie `.spv` n'est archivée ; les autres lacunes de la matrice (jeux limites supplémentaires, audit approfondi des exports, performances multi-environnements et couverture exhaustive) restent à traiter. Le statut global demeure une validation technique partielle, sans certification officielle ni équivalence complète SPSS/RStudio.


## 11. Mise à jour de preuve — commit cace383 (22 décembre 2026)

Les trois workflows associés au commit `cace38385cb1b5a0b4a1d00be8986fec6272bd35` ont terminé avec succès :

- Validation statistique ARSNH — run `51076531094` : succès ; R 4.4.3 ; références indépendantes R réussies ; **452 assertions JavaScript réussies**.
- Tests navigateur ARSNH — run `51076530909` : succès.
- Déploiement statique GitHub Pages — run `51076530933` : succès.

Le journal de la validation statistique indique explicitement : `R REFERENCE VALIDATION OK` puis `VALIDATION OK: 452 assertions de référence.`. Le laboratoire a donc franchi le contrôle automatisé configuré sur ce commit.

**Le statut général reste partiel.** Les preuves ne couvrent pas encore l'ensemble des cas limites pour toutes les méthodes, l'inspection interne systématique des exports, ni une comparaison réelle avec IBM SPSS Statistics. Aucun fichier `.spv` issu d'une exécution SPSS autorisée n'est archivé dans le pipeline. Aucune certification officielle ni équivalence complète SPSS/RStudio ne peut être revendiquée.

Traçabilité : https://github.com/moussboukarysabou-max/arsnh/actions/runs/51076531094 ; https://github.com/moussboukarysabou-max/arsnh/actions/runs/51076530909 ; https://github.com/moussboukarysabou-max/arsnh/actions/runs/51076530933.


## 12. Précision sur les contrôles d'export

L'inspection du test navigateur `tests/navigateur-laboratoire.cjs` confirme que les exports ne sont pas seulement déclenchés : les fichiers sont relus. Le CSV de base est contrôlé sur 61 lignes et 27 colonnes ; le XLSX est inspecté comme archive ZIP avec présence du classeur, des feuilles « Base de travail », « Rapport descriptif » et « Lisez-moi », ainsi que 61 lignes et 27 variables dans la feuille source ; le DOCX est contrôlé pour la présence de son XML principal et de son corps ; le PNG est contrôlé par sa signature et son en-tête IHDR. Les archives Office sont également soumises à `unzip -t`.

Cette preuve est une validation structurelle et partiellement quantitative. Elle ne suffit pas à certifier l'exactitude de chaque cellule, formule, valeur statistique, tableau Word ou pixel de graphique. Ces contrôles sémantiques restent inscrits dans les travaux à terminer.
