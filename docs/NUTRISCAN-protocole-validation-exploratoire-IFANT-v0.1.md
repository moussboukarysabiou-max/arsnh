# NUTRISCAN AFRICA — Protocole de validation exploratoire IFANT v0.1

**Date :** 31 décembre 2026  
**Statut :** protocole de recherche préliminaire, non validé et non destiné à un usage clinique ou décisionnel opérationnel.

## 1. Objectif

Évaluer le comportement du prototype IFANT face à des séries synthétiques présentant des profils distincts : stabilité, anomalie isolée, donnée manquante et série trop courte. Le protocole vise à vérifier la cohérence des sorties, la visibilité des limites et l'absence de confusion entre signal statistique et robustesse de la preuve.

## 2. Jeu de données

Fichier : `docs/templates/NUTRISCAN-benchmark-synthetique-v0.1.csv`.

- 4 territoires fictifs ;
- 42 observations au total ;
- un indicateur unique ;
- une série stable de 12 observations ;
- une série avec anomalie isolée injectée (15,8) ;
- une série avec une observation manquante ;
- une série courte de 6 observations.

Toutes les observations sont artificielles. Elles ne décrivent aucune population réelle, aucun pays et aucune situation nutritionnelle observée. Les valeurs ne doivent pas être reprises dans un rapport public comme statistiques nationales ou locales.

## 3. Scénarios et résultats attendus

| Scénario | Cas testé | Résultat attendu / point à vérifier |
|---|---|---|
| S1 | Série stable, 12 valeurs | Pas de signal d'anomalie isolée si la règle robuste ne détecte aucun écart |
| S2 | Série avec valeur 15,8 | Signal statistique exploratoire à examiner ; aucune conclusion sanitaire automatique |
| S3 | Une valeur absente | Valeur conservée comme manquante, jamais remplacée par zéro ; nombre d'observations valides explicite |
| S4 | Série de 6 valeurs | Signal indéterminé/inadmissible si le minimum de 8 observations valides est appliqué |
| S5 | MAD nul | Signal indéterminé, aucune division par zéro ni alerte arbitraire |
| S6 | Métadonnées de provenance incomplètes | IRE doit rester faible, bloqué ou explicitement incomplet selon les règles implémentées |
| S7 | Signal fort et preuve faible | La matrice doit recommander une vérification, pas une alerte confirmée |
| S8 | Passeport importé | Les métadonnées doivent être visibles dans le rapport sans transformer une donnée déclarative en preuve vérifiée |

Ces résultats sont des critères attendus du protocole, pas des résultats déjà obtenus. Les sorties réelles doivent être consignées après exécution.

## 4. Méthodes de référence à comparer

La détection MAD du prototype doit être comparée, sur les mêmes séries, à des approches simples et documentées :
- médiane et écart absolu médian (MAD), avec seuil explicite ;
- moyenne et écart-type, uniquement comme référence descriptive sensible aux valeurs extrêmes ;
- règle de l'écart interquartile (IQR) ;
- inspection graphique de la série chronologique.

La comparaison doit préciser les seuils, les hypothèses, les limites pour petits échantillons et le comportement en cas de MAD nul. Les méthodes ne doivent pas être présentées comme interchangeables ni comme seuils cliniques.

## 5. Mesures à consigner

Pour chaque scénario :
- nombre de lignes importées et observations valides ;
- nombre et nature des données manquantes ;
- médiane, MAD et seuil effectivement appliqué ;
- statut SVN affiché ;
- statut et justification IRE ;
- résultat de la matrice IRE/SVN ;
- message explicatif affiché à l'utilisateur ;
- erreurs d'import, d'export ou de calcul ;
- version du navigateur, du système et du prototype ;
- capture ou export anonymisé du résultat.

## 6. Critères d'acceptation préliminaires

1. Les quatre séries sont identifiées séparément par territoire.
2. Une valeur manquante reste manquante.
3. Une série sous le minimum requis n'est pas traitée comme une série suffisamment documentée pour le test SVN.
4. Le cas MAD nul est explicitement indéterminé.
5. Le signal statistique n'est jamais décrit comme diagnostic, urgence confirmée ou prévision.
6. Une preuve insuffisante ne peut être masquée par un signal élevé.
7. Les limites et la provenance accompagnent les résultats exportés.
8. Les données synthétiques sont clairement étiquetées comme telles.

Un seul échec sur les critères 2 à 7 bloque l'acceptation de la version testée.

## 7. Limites

Ce jeu est petit, univarié et entièrement synthétique. Il ne permet pas d'estimer sensibilité, spécificité, valeur prédictive, taux de fausses alertes, robustesse inter-pays ou utilité opérationnelle. Il ne remplace pas une validation sur données réelles autorisées, représentatives et contextualisées.

La validation ultérieure devra utiliser des séries historiques documentées, des définitions harmonisées, des périodes et territoires comparables, des données de référence indépendantes et une revue par des spécialistes de la nutrition, de la statistique et de la surveillance.

## 8. Feuille de résultats

À compléter uniquement après exécution effective :

| Scénario | Exécuté ? | Résultat observé | Conforme ? | Preuve / référence |
|---|---|---|---|---|
| S1 | Non | — | Non évalué | — |
| S2 | Non | — | Non évalué | — |
| S3 | Non | — | Non évalué | — |
| S4 | Non | — | Non évalué | — |
| S5 | Non | — | Non évalué | — |
| S6 | Non | — | Non évalué | — |
| S7 | Non | — | Non évalué | — |
| S8 | Non | — | Non évalué | — |

**Conclusion :** le protocole et le jeu de test sont préparés. Aucune validation fonctionnelle, statistique, clinique ou opérationnelle n'est revendiquée tant que les scénarios n'ont pas été exécutés et documentés.
