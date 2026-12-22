# Dossier de validation du Laboratoire des données ARSNH

Version du dossier : 0.1.0  
Date de l'audit initial : 22 décembre 2026  
Branche examinée : `main`  
Révision examinée : `c2ab59c04cd93567d557171d37b1f0802242576d`

## 1. Objet et portée

Ce dossier organise la validation scientifique, numérique, fonctionnelle et technique du fichier `laboratoire-donnees.html`. Il distingue explicitement :

- **test automatisé réussi** : le scénario défini a été exécuté et a satisfait ses assertions ;
- **référence numérique indépendante** : une valeur attendue a été calculée sous R et utilisée comme valeur de comparaison ;
- **test navigateur** : un parcours de l'interface a été exécuté avec Playwright ;
- **non vérifié** : aucune preuve d'exécution suffisante n'est disponible ;
- **validation comparative SPSS** : elle exige une exécution réelle de SPSS avec les mêmes données, options et conventions statistiques.

Un succès de CI ne constitue ni une certification officielle IBM SPSS/Posit, ni une preuve universelle d'équivalence avec ces logiciels.

## 2. État des preuves au 22 décembre 2026

Sur la révision examinée, les exécutions GitHub Actions suivantes sont terminées avec succès :

| Contrôle | Exécution | Conclusion |
|---|---:|---|
| Tests navigateur ARSNH | 51047763868 | Réussie |
| Déploiement du contenu statique | 51047763780 | Réussie |
| Validation statistique ARSNH | 51047763774 | Réussie |
| Build et déploiement GitHub Pages | 51047762050 | Réussie |

Le workflow statistique installe Node.js 20 et R 4.4, exécute `Rscript tests/references-statistiques.R`, puis `node tests/validation-statistique.cjs`.

Ces résultats établissent que les contrôles automatisés présents dans le dépôt passent sur cette révision. Ils ne valident pas automatiquement les fonctions qui ne sont pas couvertes par les tests.

## 3. Couverture actuellement étayée par les tests

Les scripts existants comportent des contrôles portant notamment sur :

- lois de Student, Fisher-Snedecor et Khi-deux ;
- test exact de Fisher ;
- test t de Welch et intervalles de confiance ;
- ANOVA de Welch, correction de Holm et Kruskal-Wallis ;
- Mann-Whitney avec ex æquo et correction de continuité ;
- corrélations de Pearson et Spearman ;
- régression linéaire, régression logistique et diagnostics associés ;
- validation croisée stratifiée de la régression logistique ;
- tableaux de contingence, V de Cramér et statistiques d'accord ;
- concordance mère-enfant : préparation des paires, critères d'éligibilité, Spearman et kappa ;
- statistiques descriptives, quantiles et valeurs manquantes ;
- import CSV, normalisation des colonnes, limites de taille et protection contre l'injection de formules ;
- parcours navigateur des analyses, graphiques, importations et exports ;
- initialisation de WebR, synchronisation d'une base, exécution de code R et génération d'un graphique.

Le script R de référence vérifie indépendamment plusieurs valeurs numériques, notamment Fisher, Welch, ANOVA de Welch, Kruskal-Wallis, Pearson, Spearman, régression linéaire, régression logistique et indicateurs de concordance dyadique.

## 4. Limites à lever avant toute déclaration d'équivalence complète

1. **SPSS n'a pas été exécuté dans les preuves consultées.** Aucune sortie SPSS réelle, issue d'une version identifiée et de paramètres documentés, n'est disponible ici.
2. **La comparaison R/JavaScript n'est pas encore un banc universel couvrant chaque méthode.** Les références R et les assertions JavaScript existent, mais toutes les procédures et tous les paramètres ne sont pas encore reliés par un protocole de comparaison exhaustif.
3. **Les tests navigateur vérifient des parcours et des sorties, mais pas nécessairement la justesse de chaque cellule de chaque export** (XLSX, DOCX, PNG, CSV).
4. **La robustesse statistique doit être étendue** aux cas limites : données très déséquilibrées, distributions extrêmes, valeurs manquantes selon les méthodes, petits effectifs, séparation logistique, colinéarité, matrices singulières, catégories rares et données pondérées si cette option est proposée.
5. **Les hypothèses et conventions doivent être affichées** pour chaque analyse : traitement des valeurs manquantes, bilatéralité, correction de continuité, méthode exacte/asymptotique, ddl, IC, seuil alpha, gestion des ex æquo et règles de convergence.
6. **Une validation scientifique externe** par un biostatisticien indépendant reste nécessaire avant de présenter le laboratoire comme un logiciel certifié ou comme un substitut universel à SPSS/RStudio.

## 5. Protocole de validation à appliquer

Pour chaque méthode statistique :

1. Définir précisément l'estimand, les hypothèses, les conditions d'application et les conventions.
2. Constituer des jeux de données de référence déterministes, incluant cas nominal et cas limites.
3. Calculer les références avec R (fonctions et version précisées).
4. Calculer les mêmes résultats dans le moteur ARSNH avec les mêmes options.
5. Comparer statistique, degrés de liberté, erreur-type, intervalle de confiance, p-value et effectifs selon le cas.
6. Définir une tolérance numérique justifiée et vérifier les écarts.
7. Tester les erreurs attendues et les messages de refus lorsque les hypothèses ne sont pas satisfaites.
8. Exécuter les tests d'intégration dans le navigateur et vérifier le contenu réel des fichiers exportés.
9. Lorsque SPSS est disponible, reproduire le même protocole dans une version identifiée de SPSS et archiver les sorties.
10. Faire relire le protocole et les résultats par un biostatisticien indépendant.

## 6. Règles de décision

| Statut | Critère |
|---|---|
| À inventorier | Fonction repérée, couverture non établie |
| En cours | Références ou tests partiels disponibles |
| Testé automatiquement | Assertions CI réussies sur la révision identifiée |
| Comparé à R | Même jeu de données et mêmes options comparés à une référence R documentée |
| Comparé à SPSS | Sortie SPSS réelle, version et options archivées |
| Validé scientifiquement | Comparaisons, cas limites, hypothèses et revue indépendante documentés |

Aucune méthode ne doit passer au statut supérieur sur la seule base de la présence d'une fonction ou d'un test de structure.

## 7. Références techniques et reproductibilité

- Script de référence R : `tests/references-statistiques.R`
- Tests numériques JavaScript : `tests/validation-statistique.cjs`
- Tests d'intégration navigateur : `tests/navigateur-laboratoire.cjs`
- Workflow statistique : `.github/workflows/validation-statistique.yml`
- Workflow navigateur : `.github/workflows/tests-navigateur.yml`

Pour reproduire les contrôles statistiques dans un environnement compatible :

```bash
Rscript tests/references-statistiques.R
node tests/validation-statistique.cjs
```

Pour reproduire les tests navigateur, installer les dépendances du projet et lancer le serveur local attendu par le workflow navigateur avant :

```bash
node tests/navigateur-laboratoire.cjs
```

## 8. Conclusion de l'audit initial

**Conclusion : validation automatisée partielle réussie ; équivalence complète avec SPSS/RStudio non démontrée ; certification officielle non acquise.**

La révision examinée dispose déjà d'une base de tests substantielle et de contrôles CI réussis. La suite du travail doit renforcer le banc de comparaison méthode par méthode, vérifier le contenu des exports, documenter les conventions et obtenir des sorties SPSS réelles avant toute revendication d'équivalence SPSS.
