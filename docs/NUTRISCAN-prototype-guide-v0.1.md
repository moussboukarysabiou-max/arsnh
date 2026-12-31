# NUTRISCAN AFRICA — Prototype IFANT v0.1

Prototype autonome de contrôle exploratoire des données nutritionnelles.

## Fichiers
- `nutriscan-africa.html` : application autonome, sans dépendance externe ni connexion à une base de données.
- `docs/templates/NUTRISCAN-exemple-donnees-synthetiques.csv` : jeu de données entièrement fictif pour tester le parcours.

## Utilisation
Ouvrir le fichier HTML dans un navigateur récent, charger un CSV UTF-8, vérifier l'association des colonnes, puis lancer l'analyse. Les résultats peuvent être exportés en JSON et CSV.

## Fonctions présentes
1. Import CSV local et détection du séparateur.
2. Association des colonnes indicateur, date, valeur, territoire et source.
3. Contrôles élémentaires : valeurs manquantes, dates invalides et doublons potentiels.
4. IRE descriptif basé sur huit dimensions documentaires notées 0, 1, 2 ou N.A. Le score est bloqué si une dimension critique n'est pas évaluée ou si moins de cinq dimensions sont applicables.
5. Signal temporel exploratoire par médiane/MAD, sur une série de huit observations valides au minimum.
6. Export local des résultats et observations contrôlées.

## Limites et précautions
- Le prototype ne calcule pas de prévalence à partir de microdonnées et ne tient pas encore compte des pondérations, grappes, strates ou intervalles de confiance.
- Il ne compare pas des territoires ou indicateurs de définitions différentes.
- Le signal MAD est un détecteur de valeurs atypiques au sein d'une série ; il n'est ni un seuil de santé publique, ni une prévision, ni une alerte officielle.
- Les dimensions IRE doivent être évaluées par un utilisateur. Le score est descriptif et n'est pas une validation de l'enquête.
- Aucune donnée n'est envoyée à un serveur. Ne pas importer de données nominatives ou sensibles dans un prototype non homologué.
- Le jeu d'exemple est synthétique et ne décrit aucune population réelle.

## État
Version de démonstration fonctionnelle côté navigateur. Validation scientifique, tests utilisateurs, sécurité, accessibilité approfondie, prise en charge XLSX et protocole d'alerte restent à réaliser avant tout déploiement opérationnel.
