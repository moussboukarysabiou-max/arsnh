# NUTRISCAN AFRICA — Plan de recette de la version candidate 0.1.1
**Date :** 31 décembre 2026  
**Statut :** plan de recette ; les tests navigateur et l'exécution CI ne sont pas encore attestés.

## 1. Correctif de la version 0.1.1
Une séquence de séparation de ligne introduite lors de l'intégration de l'import du passeport JSON a été corrigée dans le script du prototype principal. Le fichier source relu contient désormais un véritable saut de ligne entre le gestionnaire d'import et la fonction suivante. Ce contrôle textuel ne remplace pas l'analyse syntaxique du script par Node ni un essai dans le navigateur.

## 2. Parcours de recette — passeport
| ID | Action | Résultat attendu | Preuve à conserver |
|---|---|---|---|
| P01 | Ouvrir le générateur | Formulaire affiché sur écran large et mobile | Capture et navigateur |
| P02 | Soumettre sans champs requis | Génération refusée par validation HTML | Capture |
| P03 | Fin de période antérieure au début | Message d'erreur, aucun fichier | Capture |
| P04 | Créer un passeport valide | Fichier JSON téléchargé | Fichier anonymisé |
| P05 | Réouvrir le JSON | JSON valide, accents conservés | Résultat parseur |
| P06 | Déclarer une incompatibilité | Statut comparabilité non établie | JSON |
| P07 | Laisser des contrôles inconnus | Statut indéterminé | JSON |
| P08 | Imprimer / PDF | Document lisible, sans éléments coupés | PDF de test |

## 3. Parcours de recette — IFANT
| ID | Action | Résultat attendu | Preuve à conserver |
|---|---|---|---|
| I01 | Charger le CSV synthétique | Import des lignes et colonnes détectées | Capture |
| I02 | Importer le passeport valide | Schéma reconnu, référence source préremplie | Capture |
| I03 | Importer un JSON malformé | Import refusé avec message compréhensible | Capture |
| I04 | Importer un autre schéma | Import refusé | Capture |
| I05 | Calculer l'IRE avec dimension critique non renseignée | IRE bloqué | Rapport |
| I06 | Calculer l'IRE avec moins de cinq dimensions applicables | IRE bloqué | Rapport |
| I07 | Calculer le SVN avec moins de huit observations valides | Résultat indéterminé | Rapport |
| I08 | Calculer le SVN avec MAD nul | Résultat indéterminé, pas de division par zéro | Rapport |
| I09 | Exporter le rapport IFANT | JSON valide contenant les métadonnées du passeport | Fichier |
| I10 | Exporter les observations | CSV valide, valeurs manquantes conservées | Fichier |

## 4. Matrice appareils / navigateurs
Effectuer les parcours P01, P04, P08, I01, I02, I09 et I10 sur :
- Windows : Chrome et Firefox récents ;
- Android : Chrome ;
- iPhone/iPad : Safari ;
- macOS : Safari, si disponible.

Consigner versions exactes, dimensions d'écran, date, résultat et anomalies. Ne pas déclarer « compatible tous appareils » à partir d'un seul navigateur.

## 5. Contrôles techniques automatisés
Le workflow `.github/workflows/nutriscan-checks.yml` doit être exécuté sur GitHub Actions. Vérifier :
- présence d'une exécution associée au commit ;
- statut final vert ;
- logs montrant l'analyse syntaxique des deux scripts et les assertions d'intégration.

Au moment de la rédaction, aucune exécution de workflow n'a été retournée par l'outil GitHub consulté. Le statut CI doit donc rester « non confirmé ».

## 6. Critères de sortie
La version candidate ne peut être déclarée prête pour démonstration qu'après :
1. succès du contrôle syntaxique automatisé ;
2. réussite des parcours P04, P05, I02, I03, I05, I07, I09 et I10 ;
3. absence de défaut bloquant sur les appareils ciblés ;
4. conservation des fichiers de preuve de test ;
5. validation du texte de présentation et des limites.

La validation scientifique et l'étude d'antériorité sont des chantiers distincts et ne sont pas remplacés par cette recette logicielle.

## 7. Règle de communication
Employer « prototype expérimental », « contrôle statique » et « tests simulés » selon les preuves disponibles. Ne pas annoncer « certifié », « validé scientifiquement », « prédictif », « déployé partout » ou « brevetable » sans preuve correspondante.
