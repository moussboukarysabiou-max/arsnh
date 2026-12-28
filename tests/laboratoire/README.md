# Validation du Laboratoire — mode opératoire

## Exécution de la référence indépendante

Prérequis : R 4.1 ou version ultérieure. Aucun package additionnel n'est requis.

Depuis la racine du dépôt :

```bash
Rscript tests/laboratoire/reference-dyades.R
```

Le script vérifie d'abord les colonnes, les identifiants, les valeurs manquantes, les indicateurs binaires et les critères d'éligibilité. L'âge de l'enfant est exprimé en mois révolus, comme dans le module opérationnel de concordance. Il calcule ensuite les scores mère/enfant, l'accord catégoriel et la corrélation de Pearson, puis écrit `resultats-reference-R.json`.

## Comparaison obligatoire

Comparer les résultats du Laboratoire ARSNH à ceux du script R sur exactement les mêmes observations. Vérifier notamment :
- score mère : 5, 6, 4, 10 ;
- score enfant : 5, 4, 8, 3 ;
- accord catégoriel : 1/4 (25 %) ;
- corrélation de Pearson : environ -0,8214005084.

Toute différence doit être investiguée avant correction. Ne pas modifier les valeurs attendues pour faire passer un test.

## Cas limites d’éligibilité

Un second jeu synthétique cible les bornes d’âge, la grossesse, les données manquantes, les identifiants dupliqués et les indicateurs incomplets. Exécuter :

```bash
Rscript tests/laboratoire/reference-cas-limites-dyades.R
```

Résultats attendus : 4 couples valides ; 2 lignes appartenant à un identifiant dupliqué ; 5 lignes non éligibles ; 1 ligne avec éligibilité manquante ; 3 lignes exclues au total pour identifiant ou données incomplètes (dont la ligne d’éligibilité manquante). Les identifiants dupliqués sont comptés séparément des exclusions ordinaires. Le fichier `attendus-cas-limites-dyades.json` détaille les cas.

## Limites

Ce script constitue une référence indépendante pour un petit jeu synthétique seulement. Il ne valide pas les autres modules statistiques, les exports, l'interface navigateur, la sécurité, ni la pertinence clinique des indicateurs. Une campagne complète doit ajouter des jeux de tests dédiés aux cas limites et comparer les méthodes inférentielles à des résultats de référence préenregistrés.
