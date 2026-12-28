# ARSNH — Plan de validation du Laboratoire de données

Version 1.0 — 28 décembre 2026

## Statut
Ce plan organise une campagne reproductible. Il ne certifie pas le logiciel : aucun test n'est réputé réussi avant exécution et archivage des preuves.

## Principes
1. Comparer les résultats à une référence indépendante (R ou Python), versions consignées.
2. Conserver entrées, scripts, sorties attendues, paramètres et journaux.
3. Séparer tests unitaires, intégration, navigateur, statistiques et validation scientifique.
4. Ne jamais présenter des données synthétiques comme des observations humaines.
5. Ne jamais inférer une causalité à partir d'une association transversale.

## Domaine A — Qualité des données
Tester les identifiants dupliqués, valeurs manquantes, valeurs hors domaine, indicateurs non binaires, âges incohérents, encodage, guillemets CSV, champs multilignes, limites d'importation et neutralisation des formules de tableur dans les exports.

## Domaine B — Diversité alimentaire mère–enfant
- Mère : 10 groupes, score 0–10, seuil de diversité minimale >=5.
- Enfant 6–23 mois : 8 groupes, score 0–8, seuil >=5.
- Éligibilité du jeu de test : âge enfant 183–729 jours, mère 15–49 ans, grossesse exclue.
- Les 18 indicateurs doivent être binaires. Une valeur manquante ne doit pas être convertie silencieusement en zéro.
- Distinguer corrélation des scores, accord catégoriel, kappa et accord groupe par groupe.

## Domaine C — Statistiques
Vérifier Welch, ANOVA de Welch, khi-deux/Fisher, corrélations et régressions, y compris petits effectifs, cellules nulles, variance nulle, séparation logistique, données manquantes, valeurs extrêmes, intervalles de confiance, tailles d'effet et corrections de multiplicité. Un test de normalité ne doit pas être l'unique règle de sélection d'une méthode.

## Domaine D — Exports et robustesse
Comparer CSV/XLSX/DOCX aux résultats affichés. Tester les erreurs CDN/réseau, l'interruption d'import, les grands fichiers, Chrome/Firefox/Edge, ordinateur/mobile et le mode hors ligne annoncé.

## Fixtures
- `tests/laboratoire/qualite-donnees-synthetique.csv` : anomalies volontaires.
- `tests/laboratoire/dyades-diversite-synthetiques.csv` : quatre dyades admissibles.
- `tests/laboratoire/attendus-dyades-diversite.json` : résultats arithmétiques attendus.

## Critères d'acceptation
T01 import sans altération; T02 scores maternels exacts; T03 scores enfants exacts; T04 seuils appliqués indépendamment; T05 anomalies détectées sans suppression silencieuse; T06 matrice d'accord exacte; T07 corrélation concordante avec la référence indépendante; T08 exports identiques; T09 erreurs explicites; T10 parcours navigateur ordinateur/mobile réussi.

Tolérance par défaut pour les fixtures numériques simples : 1e-8, à confirmer et documenter avant comparaison. Les dénominateurs et règles de données manquantes doivent être identiques entre application et référence.

## Éthique et décision
Les fixtures sont entièrement synthétiques. Aucune donnée identifiable ne doit être commise dans le dépôt. Toute étude sur des enfants exige les autorisations éthiques et le consentement requis. Les données réelles exigent minimisation, contrôle d'accès, chiffrement et politique de conservation.

Décision : geler les évolutions fonctionnelles majeures jusqu'à l'exécution de T01–T10, corriger les écarts, puis publier un rapport de validation signé par les responsables scientifique et technique. À ce stade, l'exécution navigateur et la comparaison indépendante restent à réaliser; aucune validation à 100 % n'est revendiquée.
