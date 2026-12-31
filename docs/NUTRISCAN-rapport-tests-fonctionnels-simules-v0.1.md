# NUTRISCAN AFRICA — Rapport complémentaire de tests fonctionnels simulés

Date : 31 décembre 2026  
Application : `nutriscan-africa.html` — IFANT v0.1

## Méthode

Le script de l'application a été exécuté dans un environnement JavaScript isolé avec une interface DOM simulée. Les interactions principales ont été déclenchées comme le ferait un utilisateur. Cette méthode vérifie le flux logique de l'application, mais ne remplace pas un essai dans un navigateur graphique réel.

## Scénarios exécutés

| Scénario | Résultat observé | Statut |
|---|---|---|
| Charger l'exemple CSV intégré | 12 observations importées | Réussi |
| Contrôler les valeurs manquantes | 1 valeur vide conservée comme manquante | Réussi |
| Aperçu des observations | La valeur 15,8 apparaît dans l'aperçu | Réussi |
| Calcul IRE avec huit dimensions à 2 | IRE = 100/100 | Réussi |
| Dimension critique « provenance » notée 0 | IRE bloqué | Réussi |
| Moins de cinq dimensions applicables | IRE bloqué | Réussi |
| Analyse SVN de la série synthétique | 11 valeurs valides, médiane 8,2, MAD 0,1 | Réussi |
| Détection du point synthétique atypique | Valeur 15,8 détectée, z robuste ≈ 51,262 au seuil 3,5 | Réussi |
| Export JSON | JSON valide ; IRE et SVN présents | Réussi |
| Export CSV | En-têtes et observations exportés, y compris valeur vide | Réussi |

## Interprétation prudente

Le point atypique est volontairement intégré au jeu de données fictif pour tester le fonctionnement du calcul. Le score IRE de 100/100 correspond uniquement au scénario artificiel où toutes les dimensions sont notées 2. Ces résultats ne constituent pas une validation de terrain, ni une preuve de performance prédictive.

## Statut actualisé

**Flux logique principal testé avec succès en environnement simulé.**  
**À faire avant toute démonstration publique :** essais manuels sur Chrome, Firefox, Edge et Safari ; tests sur Android/iOS ; test sur fichiers CSV réels anonymisés et documentés ; vérification de l'accessibilité et de l'ergonomie ; validation indépendante des choix méthodologiques.

Aucun test navigateur graphique réel n'est revendiqué dans ce rapport.
