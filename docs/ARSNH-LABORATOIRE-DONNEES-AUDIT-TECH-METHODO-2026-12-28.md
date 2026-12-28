# ARSNH — Audit technique et méthodologique ciblé du Laboratoire des données
**Date :** 28 décembre 2026  
**Fichier audité :** `laboratoire-donnees.html`  
**Blob GitHub consulté :** `5c32a5cb3a032c7ff44e8b71bddcb0bef6ee7ab8`  
**Nature du contrôle :** inspection statique du code source, sans exécution navigateur ni validation numérique indépendante.

## 1. Périmètre fonctionnel constaté

Le laboratoire comprend des modules de :
- import de fichiers CSV, TXT et Excel ;
- contrôle de qualité, valeurs manquantes et doublons ;
- statistiques descriptives et visualisations ;
- tests du Chi-deux, Fisher, t de Welch et ANOVA ;
- corrélations, régression linéaire et logistique ;
- tests non paramétriques ;
- analyse appariée de diversité alimentaire mère–enfant ;
- export de tableaux et graphiques ;
- moteur R dans le navigateur via WebR.

Le code contient des contrôles d'import : maximum annoncé de 100 000 lignes, 500 colonnes, 2 000 000 cellules, 20 Mo par fichier et 1 000 000 caractères par cellule. Ces limites sont des garde-fous d'interface, pas une garantie contre tous les fichiers malformés ou malveillants.

## 2. Points positifs observés dans le code

- Les en-têtes dupliqués sont renommés afin de préserver des noms de colonnes distincts.
- Le parseur CSV gère les champs entre guillemets, les guillemets échappés et les retours à la ligne ; il rejette plusieurs formats malformés.
- Les exports CSV préfixent certains contenus susceptibles d'être interprétés comme des formules de tableur.
- Les tableaux HTML utilisent une fonction d'échappement des contenus.
- Les analyses t et ANOVA utilisent les observations disponibles et affichent les effectifs exclus.
- L'ANOVA comprend des diagnostics d'hétérogénéité (Brown–Forsythe), une option de Welch et des comparaisons post-hoc avec correction de Holm.
- La régression logistique vérifie l'effectif, le nombre d'événements, la singularité et la convergence ; une validation croisée stratifiée est prévue.
- Le module dyadique exige dix indicateurs maternels et huit indicateurs enfant, un identifiant, l'âge maternel, l'âge de l'enfant en mois et le statut de grossesse. Il exclut les couples non éligibles et les identifiants dupliqués.

Ces constats décrivent les mécanismes présents dans le code. Ils ne prouvent pas encore l'exactitude des résultats numériques sur des jeux de référence.

## 3. Points de vigilance prioritaires

### P1 — Poids du document HTML
Le fichier consulté pèse environ **1,52 Mo**. Il contient **18 images intégrées en base64**, représentant environ **1,31 million de caractères base64** (environ 0,94 Mio de données binaires estimées). Cela augmente le poids initial du document, ralentit potentiellement le chargement et complique la maintenance.

**Action recommandée :** déplacer les images décoratives vers des fichiers WebP séparés dans un répertoire d'images, compresser et dimensionner chaque visuel, puis vérifier les chemins Pages et le précache PWA. Préserver les droits et licences des images.

### P1 — Version du moteur R
Le moteur est importé depuis `https://webr.r-wasm.org/latest/webr.mjs`. Le canal `latest` peut évoluer sans modification du dépôt et rendre les analyses moins reproductibles.

**Action recommandée :** choisir une version WebR stable après vérification de la documentation officielle, la figer explicitement, documenter la version R et tester l'initialisation, la synchronisation, les graphiques et la récupération après erreur. Ne pas choisir arbitrairement un numéro de version.

### P1 — Validation numérique indépendante
Les fonctions statistiques sont présentes, mais aucun jeu de tests de référence automatisé n'a été exécuté dans le cadre de cet audit.

**Action recommandée :** comparer les résultats à des références indépendantes (R ou logiciel statistique validé) pour des jeux synthétiques dont les résultats attendus sont connus : tableaux 2×2, Fisher bilatéral, Welch à variances inégales, ANOVA de Welch, correction de Holm, corrélations avec ex æquo, régression linéaire et logistique.

### P1 — Module de concordance mère–enfant
Le code vérifie l'âge maternel 15–49 ans, l'enfant de 6 à moins de 24 mois et l'absence de grossesse. Il attend des indicateurs binaires déjà codés 0/1 et des colonnes d'âge enfant en mois entiers.

**Action recommandée :** afficher explicitement cette convention de codage avant le lancement, tester les valeurs manquantes et non binaires, vérifier les limites 6 et 24 mois, et conserver un journal des exclusions. Si l'âge est fourni en jours ou en années, exiger une conversion documentée au lieu d'une interprétation automatique.

### P2 — Interprétation statistique
- Le test de Jarque–Bera doit rester un diagnostic indicatif et ne pas servir seul à décider de la méthode.
- Les tests post-hoc de Welch et leurs intervalles individuels doivent être distingués des intervalles simultanés ; le code indique déjà que les IC affichés ne sont pas ajustés.
- La validation croisée déterministe est reproductible, mais doit être présentée comme validation interne, pas comme validation externe.
- Les performances apparentes et celles de validation croisée doivent rester clairement séparées.
- Les analyses transversales et les associations ne permettent pas d'inférer une causalité.

### P2 — Dépendances et disponibilité
Le laboratoire dépend de ressources externes pour certains composants, notamment jsPDF, SheetJS chargé dynamiquement depuis plusieurs CDN et WebR. L'absence de connexion ou une modification de fournisseur peut empêcher certaines fonctions.

**Action recommandée :** afficher clairement l'état de chaque dépendance, fournir un message de repli utile, figer les versions testées et définir une stratégie de disponibilité hors ligne réaliste. Ne pas mettre en cache aveuglément de gros modules WebAssembly sans tester le quota et les mises à jour.

## 4. Plan de tests de référence

| Module | Jeu de test | Résultat attendu à contrôler |
|---|---|---|
| Import CSV | Délimiteurs virgule, point-virgule, tabulation ; champs cités multilignes | Dimensions, valeurs et en-têtes identiques à la source |
| Import Excel | Plusieurs feuilles, cellules vides formatées, en-têtes dupliqués | Feuille sélectionnée et colonnes correctes |
| Qualité | Valeurs manquantes, doublons exacts, lignes vides | Comptages exacts et exclusions documentées |
| Chi-deux | Tableau 2×2 avec effectifs attendus suffisants | Statistique, ddl et p concordants avec R |
| Fisher | Tableau 2×2 avec petits effectifs | p bilatérale concordante avec une référence |
| Welch | Deux groupes de tailles et variances différentes | Différence, ddl de Welch, IC95 et p concordants |
| ANOVA de Welch | Trois groupes avec variances inégales | F, ddl et p concordants |
| Holm | Plusieurs valeurs p connues | Valeurs ajustées monotones et plafonnées à 1 |
| Corrélation | Données monotones, constantes, valeurs ex æquo | Pearson/Spearman et cas non calculables corrects |
| Régression linéaire | Modèle simulé avec coefficients connus | Coefficients, résidus, erreurs-types et diagnostics |
| Régression logistique | Données simulées sans séparation complète | Coefficients, OR, IC, convergence et validation croisée |
| Concordance dyadique | Couples éligibles, non éligibles, doublons, valeurs 0/1 manquantes | N inclus/exclus, scores, seuils, corrélation et kappa concordants |
| Export | CSV, Excel, PDF et graphiques | Fichiers lisibles, libellés et valeurs conservés |

Chaque jeu de référence doit être versionné, accompagné de la sortie attendue et de la tolérance numérique admise. Les données de test doivent être fictives et ne contenir aucune information personnelle.

## 5. Séquence recommandée de remédiation

1. Construire les jeux de tests statistiques de référence et vérifier les résultats.
2. Stabiliser la version de WebR et documenter les dépendances.
3. Externaliser et optimiser les 18 images intégrées.
4. Tester le module dyadique sur des données synthétiques couvrant toutes les règles d'éligibilité.
5. Tester les exports et les parcours d'erreur.
6. Effectuer des tests navigateur sur ordinateur et mobile, en ligne et hors ligne.
7. Publier un rapport de validation avec versions, jeux de tests, résultats, limites et anomalies restantes.

## 6. Conclusion

Le laboratoire possède une couverture fonctionnelle ambitieuse et plusieurs garde-fous utiles. Les principaux risques identifiés à ce stade concernent le poids du document, la dépendance à une version WebR non figée et l'absence de validation numérique indépendante démontrée.

**Décision :** poursuivre la consolidation en environnement de test. Ne pas présenter le laboratoire comme validé pour des analyses décisionnelles ou cliniques avant la réussite des tests de référence et une revue méthodologique indépendante.
