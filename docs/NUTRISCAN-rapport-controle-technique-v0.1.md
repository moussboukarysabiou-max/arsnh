# NUTRISCAN AFRICA — Rapport de contrôle technique v0.1

Date du contrôle : 31 décembre 2026  
Fichier contrôlé : `nutriscan-africa.html`  
Version : prototype IFANT v0.1

## Contrôles automatisés réalisés sur le code

| Contrôle | Résultat | Observation |
|---|---|---|
| Compilation syntaxique du JavaScript embarqué | Réussi | Le script a été extrait et compilé sans erreur de syntaxe. |
| Valeurs manquantes | Réussi | Les cellules vides sont conservées comme valeurs manquantes, pas converties en zéro. |
| Blocage IRE sur dimension critique notée 0 | Réussi | Le calcul est bloqué si une dimension critique est non évaluée ou insuffisante. |
| Blocage IRE sous cinq dimensions applicables | Réussi | Le score reste non calculable si moins de cinq dimensions sont applicables. |
| Minimum d'observations SVN | Réussi | La série doit contenir au moins huit valeurs valides et datées. |
| Détection sur l'exemple synthétique | Réussi | Médiane 8,20 ; MAD 0,10 ; z robuste de la valeur 15,8 = 51,26 ; le point dépasse le seuil 3,5. |
| Absence d'appel réseau / clé API | Réussi | Aucun appel fetch, XMLHttpRequest, Supabase ou clé API repéré dans le fichier. |

## Scénarios de recette à exécuter dans un navigateur

1. Ouvrir `nutriscan-africa.html` dans Chrome, Firefox, Edge et Safari.
2. Charger le jeu synthétique fourni et vérifier que 12 lignes sont importées.
3. Vérifier que la ligne sans valeur est comptée comme manquante et n'est pas remplacée par zéro.
4. Vérifier que la valeur atypique 15,8 est signalée dans la série Zone A.
5. Évaluer les huit dimensions IRE avec 2 : l'IRE attendu est 100/100.
6. Mettre Provenance à 0 : l'IRE doit être bloqué.
7. Laisser moins de cinq dimensions applicables : l'IRE doit être bloqué.
8. Choisir une série de moins de huit valeurs valides : le SVN doit rester indéterminé.
9. Exporter le rapport JSON et le CSV contrôlé, puis vérifier leur ouverture.
10. Tester sur téléphone, notamment les sélecteurs, les tableaux et les boutons.

## Limites du contrôle

Ces contrôles valident la syntaxe, des règles de calcul ciblées et des propriétés statiques du code. Ils ne remplacent pas une recette de bout en bout dans un navigateur réel. Aucun test n'a encore été réalisé sur des données nutritionnelles réelles, aucune validation scientifique indépendante n'a été conduite et le déploiement GitHub Pages n'a pas été confirmé.

## Décision

**Statut : prototype techniquement contrôlé sur les règles de base ; recette navigateur et validation scientifique encore nécessaires.**

Ne pas utiliser le SVN comme alerte sanitaire, seuil de décision clinique ou prévision. Ne pas publier de résultats issus de données réelles avant vérification des définitions, unités, plans d'échantillonnage, pondérations, dénominateurs et métadonnées.
