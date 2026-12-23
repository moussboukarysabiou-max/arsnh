# ARSNH — Référentiel scientifique et plan d'évolution du Laboratoire de données

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** document de cadrage et d'amélioration. Il ne constitue pas une preuve que les évolutions proposées sont déjà implémentées.

## 1. Diagnostic de départ

Le fichier `laboratoire-donnees.html` constitue déjà un laboratoire web orienté données nutritionnelles. Le dossier `VALIDATION-LABORATOIRE-STATISTIQUE.md` décrit une validation technique partielle, avec des tests automatisés JavaScript/R et des tests navigateur. Les domaines déjà documentés incluent notamment descriptif, tests de comparaison, tableaux croisés, corrélations, régression linéaire et logistique, diagnostics, concordance mère-enfant, import et exports.

Cette base est importante, mais il faut distinguer trois niveaux :
- fonctionnalité présente dans l'interface ;
- calcul vérifié par des tests internes ;
- concordance indépendante avec un logiciel de référence sur des jeux et conventions définis.

Aucune mention d'équivalence complète avec SPSS, R ou un autre logiciel ne doit être utilisée sans preuves exhaustives. La validation reste méthode par méthode et dépend des hypothèses et conventions.

## 2. Objectif général

Faire évoluer le laboratoire en environnement de travail reproductible pour les analyses de recherche en nutrition humaine, santé publique et sciences alimentaires, adapté aux étudiants, chercheurs et équipes techniques.

Le laboratoire doit guider l'utilisateur depuis la préparation du fichier jusqu'à l'interprétation et à l'export, sans masquer les limites statistiques.

## 3. Parcours analytique recommandé

### Étape 1 — Importation et traçabilité
- Import CSV/XLSX avec aperçu avant validation.
- Détection du séparateur, encodage, décimales et en-têtes.
- Identification du nom du fichier, de sa taille et de la date d'import.
- Avertissement sur les fichiers protégés, macros ou formules.
- Conservation de l'original en lecture seule dans la session.
- Création d'un identifiant de jeu de données et d'une empreinte si l'environnement le permet.

### Étape 2 — Audit et dictionnaire des variables
Pour chaque variable, afficher :
- nom technique et libellé ;
- type détecté et type confirmé ;
- unité et modalités ;
- nombre de valeurs valides et manquantes ;
- nombre de modalités distinctes ;
- minimum, maximum et statistiques utiles ;
- codes spéciaux potentiels (99, 999, 888, etc.) à confirmer par l'utilisateur.

Ne jamais convertir automatiquement un code spécial en valeur manquante sans confirmation. Signaler les doublons d'identifiant, les lignes entièrement vides et les incohérences de format.

### Étape 3 — Préparation des données
- Filtrer et sélectionner des variables.
- Recoder des modalités avec journal des transformations.
- Créer des variables dérivées avec formule visible.
- Gérer les valeurs manquantes selon une règle explicitée.
- Repérer les observations extrêmes sans les supprimer automatiquement.
- Comparer les distributions avant et après transformation.
- Conserver un journal réversible des opérations lorsque possible.

### Étape 4 — Plan d'analyse statistique
Avant le calcul, demander ou documenter :
- question de recherche ;
- population et unité d'analyse ;
- variable dépendante et variables explicatives ;
- type de variable ;
- hypothèse nulle et alternative ;
- seuil alpha ;
- méthode de gestion des données manquantes ;
- facteurs de confusion pertinents ;
- analyse principale et analyses secondaires.

Le laboratoire peut suggérer un test, mais doit afficher les raisons et laisser le chercheur confirmer. Il ne doit pas choisir un test uniquement à partir du nom de la variable.

## 4. Catalogue de méthodes à organiser

### A. Statistiques descriptives
- Effectifs, fréquences, pourcentages et IC lorsque pertinents.
- Moyenne, écart-type, médiane, quartiles, minimum et maximum.
- Distribution par sous-groupe.
- Tableau descriptif prêt à exporter.
- Dénominateur explicite pour chaque pourcentage.

### B. Comparaison de groupes
- Test t de Student et test t de Welch.
- ANOVA et ANOVA de Welch.
- Mann–Whitney et Kruskal–Wallis.
- Comparaisons post-hoc avec correction de multiplicité.
- Tailles d'effet et intervalles de confiance, pas seulement les valeurs p.

### C. Variables catégorielles
- Khi-deux de Pearson.
- Test exact de Fisher dans les configurations prises en charge.
- Effectifs théoriques et avertissements.
- V de Cramér et résidus lorsque approprié.
- Mesures d'association adaptées au plan d'étude.

### D. Corrélations
- Pearson et Spearman.
- Nuage de points et diagnostic visuel.
- Avertissement sur non-linéarité, valeurs extrêmes et ex æquo.
- IC lorsque la méthode disponible le permet.

### E. Régression linéaire
- Modèle, coefficients, erreurs-types, IC et valeurs p.
- R² et R² ajusté.
- Diagnostics de résidus, linéarité, homoscédasticité et colinéarité.
- Repérage des observations influentes.
- Explication de la différence entre association et causalité.

### F. Régression logistique
- Codage et catégorie de référence affichés.
- Coefficients, odds ratios, IC et valeurs p.
- Vérification de convergence et séparation.
- Diagnostics de calibration et discrimination.
- Validation interne avec méthode et limites indiquées.
- Ne pas interpréter l'OR comme un risque relatif sans justification.

### G. Concordance et fiabilité
- Accord observé.
- Kappa et interprétation prudente.
- Corrélation des scores, en précisant qu'une corrélation n'est pas un accord.
- Tableaux de concordance par catégorie.
- Analyse mère-enfant : règles d'éligibilité, exclusions, groupes alimentaires et définitions documentés.

## 5. Module spécialisé : diversité alimentaire mère-enfant

Le module doit conserver une documentation méthodologique stricte :
- MDD enfant : enfants de 6–23 mois, 8 groupes alimentaires, seuil ≥5 selon la définition OMS/UNICEF 2021.
- MDD-W : femmes de 15–49 ans, 10 groupes alimentaires, seuil ≥5.
- Contrôler l'âge exact, les groupes requis et la période de rappel.
- Distinguer corrélation des scores, accord catégoriel et concordance des groupes alimentaires.
- Présenter les exclusions, données manquantes et dénominateurs.
- Ne pas qualifier une simple corrélation de concordance parfaite.

La documentation doit citer les références OMS/UNICEF applicables et indiquer toute adaptation locale.

## 6. Visualisation et restitution

Chaque analyse doit proposer, lorsque pertinent :
- tableaux lisibles ;
- histogramme et densité ;
- boîte à moustaches ;
- diagramme de dispersion ;
- graphique de proportions ;
- courbe ROC et calibration pour les modèles concernés ;
- graphiques d'effets avec IC.

Chaque graphique doit indiquer titre, axes, unité, population, effectif analysé et note méthodologique. Éviter les axes tronqués trompeurs et les graphiques décoratifs sans fonction analytique.

## 7. Rapport scientifique automatisé

Le rapport doit comporter :
1. titre de l'analyse et date ;
2. objectif et question ;
3. description du jeu de données ;
4. population et effectif initial ;
5. exclusions et données manquantes ;
6. méthodes et hypothèses ;
7. résultats numériques complets ;
8. tableaux et graphiques ;
9. interprétation descriptive et statistique ;
10. limites ;
11. conclusion proportionnée aux résultats ;
12. références méthodologiques ;
13. version du laboratoire et paramètres utilisés.

L'outil doit distinguer le texte généré automatiquement des commentaires rédigés et validés par le chercheur. Il ne doit jamais inventer une interprétation contextuelle.

## 8. Reproductibilité

Créer un dossier d'analyse exportable contenant, selon les capacités techniques :
- copie du jeu de données anonymisé ou référence à son emplacement ;
- dictionnaire de variables ;
- journal des transformations ;
- paramètres et syntaxe des analyses ;
- résultats et graphiques ;
- version de l'application ;
- références des méthodes ;
- horodatage et empreinte du jeu de données.

Les données personnelles et sanitaires identifiables ne doivent pas être téléversées dans un service public ni intégrées à un rapport partageable sans base légale, autorisation et mesures de protection adaptées.

## 9. Qualité statistique et garde-fous

- Afficher l'effectif utilisé par analyse, qui peut différer selon les variables.
- Distinguer analyse en cas complets et autres stratégies.
- Ne pas traiter automatiquement les valeurs manquantes comme zéro.
- Alerter sur les petits effectifs et cellules attendues faibles.
- Distinguer significativité statistique, importance clinique et pertinence programmatique.
- Préciser les corrections de multiplicité.
- Afficher les degrés de liberté et conventions de calcul lorsqu'ils sont pertinents.
- Signaler les modèles non convergents ou non identifiables.
- Préférer « résultat non calculable » à un résultat numérique trompeur.
- Ne pas automatiser la sélection de variables uniquement par valeurs p.

## 10. Validation logicielle et scientifique

Maintenir un registre par méthode avec les champs :
- méthode et fonctionnalité ;
- statut interface ;
- tests unitaires ;
- référence indépendante ;
- version R ou autre référence ;
- convention de calcul ;
- jeux de test ;
- tolérance ;
- date et commit ;
- limites connues.

Statuts recommandés :
- À développer ;
- Présent, non validé ;
- Tests internes réussis ;
- Comparé à R sur jeux définis ;
- Comparé à SPSS sur jeux définis ;
- Validation élargie à documenter.

Les résultats de tests automatisés ne doivent pas être transformés en déclaration de certification. Le dossier de validation doit être mis à jour après chaque changement du moteur statistique.

## 11. Sécurité et confidentialité

- Traitement local dans le navigateur lorsque possible.
- Aucun envoi silencieux de fichiers vers un serveur.
- Limites de taille et messages d'erreur explicites.
- Neutralisation des formules de tableur à l'export.
- Protection contre XSS et contenu actif.
- Suppression de la session de travail à la demande.
- Ne jamais exposer les clés secrètes côté client.
- Si stockage cloud futur : consentement, chiffrement, RLS, politique de conservation et journal d'accès.

## 12. Plan de réalisation

**Lot 1 — Audit de l'existant.**  
Cartographier chaque bouton, calcul, export, avertissement et test ; éliminer les écarts entre interface et fonctionnalités réelles.

**Lot 2 — Dictionnaire et préparation.**  
Renforcer les contrôles de types, codes manquants, transformations et journal d'opérations.

**Lot 3 — Méthodes et diagnostics.**  
Compléter les tailles d'effet, IC, diagnostics et cas limites par méthode.

**Lot 4 — Rapports reproductibles.**  
Standardiser tableaux, graphiques, interprétations et exports.

**Lot 5 — Validation comparative.**  
Exécuter des jeux de référence déterministes sous R et, lorsque disponible et autorisé, SPSS. Archiver les sorties et conventions.

**Lot 6 — Ergonomie et accessibilité.**  
Tester les parcours sur mobile et ordinateur, clavier, lisibilité et messages d'erreur.

## 13. Critères d'acceptation

Le lot ne sera considéré comme achevé que si :
1. chaque action affichée fonctionne réellement ;
2. les effectifs et exclusions sont visibles ;
3. les tests statistiques sont associés à leurs hypothèses ;
4. les résultats sont reproductibles sur un jeu synthétique de référence ;
5. les exports correspondent exactement aux résultats affichés ;
6. les cas invalides produisent des avertissements ou refus explicites ;
7. aucune donnée n'est envoyée ou partagée sans information claire ;
8. les tests automatisés et navigateur passent ;
9. la documentation des limites est à jour ;
10. aucune revendication d'équivalence ou certification non démontrée n'est affichée.

## 14. Décision pédagogique

Le laboratoire doit enseigner la démarche statistique, et non simplement produire des p-values. Il doit aider l'apprenant à comprendre pourquoi une méthode est choisie, quelles hypothèses elle exige, ce que le résultat signifie et ce qu'il ne permet pas de conclure.

**Principe directeur :** un calcul exact dans un mauvais plan d'analyse reste une mauvaise analyse.
