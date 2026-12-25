# ARSNH — Documentation technique et scientifique de l’ACSP 7.0

**Titre :** Assistant de Conception Scientifique de Protocoles (ACSP)  
**Institution porteuse :** Académie de Recherche en Nutrition Humaine (ARSNH)  
**Version documentée :** 7.0  
**Date de rédaction :** 25 décembre 2026  
**Statut :** documentation de référence de la version actuellement publiée — à réviser lors de toute évolution technique.

---

## 1. Présentation institutionnelle

L’Assistant de Conception Scientifique de Protocoles (ACSP) est un outil numérique d’appui à la conception de travaux de recherche. Il est proposé par l’ARSNH dans le cadre de son pôle d’accompagnement méthodologique.

Sa vocation est d’aider les étudiants, chercheurs et professionnels à structurer progressivement une idée de recherche, depuis la clarification du thème jusqu’à la formalisation d’un projet de protocole.

**Devise de l’ARSNH :** « La rigueur scientifique au service de la nutrition et de la santé des populations. »

L’ACSP est un outil d’aide à la réflexion et à la rédaction scientifique. Il ne constitue ni un encadreur humain, ni un comité d’éthique, ni une autorité réglementaire, ni un service de validation académique.

## 2. Accès et architecture générale

- **Interface publique :** https://moussboukarysabiou-max.github.io/arsnh/acsp.html
- **Dépôt de l’interface :** https://github.com/moussboukarysabiou-max/arsnh
- **Fichier de l’interface :** `acsp.html`
- **Branche de publication :** `main`
- **Hébergement de l’interface :** GitHub Pages
- **API applicative :** Cloudflare Worker, route `POST /api/assist`
- **Point de contrôle technique :** route `GET /health` du Worker.

L’architecture sépare l’interface web et le traitement côté serveur. Le navigateur recueille le thème, l’étape et le contexte complémentaire, puis transmet une requête JSON à l’API. Le serveur traite la demande et renvoie une réponse structurée que l’interface affiche.

La clé d’accès au fournisseur de modèle est conservée côté serveur sous forme de secret Cloudflare. Elle ne doit jamais être inscrite dans le code HTML public, dans le dépôt GitHub ou dans une documentation diffusée.

### 2.1 Composants visibles et vérifiés dans l’interface

Le fichier `acsp.html` comporte :
- un formulaire de saisie du thème ou de l’idée de recherche ;
- un sélecteur des sept étapes ;
- un champ de contexte complémentaire ;
- une zone d’affichage de la réponse ;
- une zone consacrée aux références retournées par le serveur ;
- des liens de recherche documentaire complémentaires ;
- une fonction de copie de la réponse ;
- une fonction permettant de commencer une nouvelle analyse ;
- une mémoire de travail locale, organisée par thème et par étape, via le stockage du navigateur.

La mémoire locale est propre au navigateur et à son stockage. Elle ne doit pas être considérée comme une sauvegarde institutionnelle, un dossier sécurisé de recherche ou un système de gestion des participants. L’utilisateur peut perdre cet historique en effaçant les données du navigateur ou en changeant d’appareil.

### 2.2 Services côté serveur

La configuration opérationnelle documentée utilise un Cloudflare Worker et un fournisseur de modèle génératif. Le contrôle technique du Worker a précédemment renvoyé un état opérationnel, une version 7.0, la liste des sept étapes et l’indication que le secret du fournisseur était configuré.

Ce contrôle de santé confirme la disponibilité de la route de contrôle et la présence de la configuration signalée. Il ne prouve pas, à lui seul, que chaque génération, chaque recherche bibliographique ou chaque référence produite est exacte et complète.

Les bases documentaires annoncées dans la configuration du service sont Europe PMC, PubMed et Crossref. La présence d’une base dans cette liste ne signifie pas que chaque résultat est pertinent, que le texte intégral a été consulté ou que la bibliographie est exhaustive.

## 3. Parcours méthodologique en sept étapes

L’interface propose les étapes suivantes :

| N° | Étape | Finalité |
|---|---|---|
| 1 | Diagnostic et amélioration du thème | Examiner la formulation, délimiter le sujet, identifier les ambiguïtés et apprécier la faisabilité initiale. |
| 2 | Contexte, justification et problématique | Organiser le contexte scientifique, les connaissances disponibles, les lacunes et la justification de l’étude. |
| 3 | Question, hypothèses et objectifs | Construire une question de recherche cohérente, puis des hypothèses lorsqu’elles sont pertinentes et des objectifs alignés. |
| 4 | Construction de la méthodologie | Examiner le devis, le cadre, la population, les critères, l’échantillonnage, la collecte et les considérations éthiques. |
| 5 | Variables, indicateurs et outils de mesure | Définir les variables, leurs dimensions, indicateurs, modalités, unités, sources et règles de mesure. |
| 6 | Plan d’analyse statistique | Relier chaque objectif aux variables, aux méthodes descriptives et analytiques, aux hypothèses statistiques et aux conditions d’application. |
| 7 | Élaboration du protocole complet | Assembler les éléments précédents et contrôler leur cohérence interne. |

Ces étapes forment un parcours de travail. Elles ne dispensent pas de revenir sur une étape antérieure lorsqu’une incohérence ou une information nouvelle est identifiée.

## 4. Continuité du travail entre les étapes

L’interface conserve localement les réponses par thème. Lorsqu’une nouvelle étape est demandée, elle peut transmettre au serveur une sélection des réponses précédentes afin de maintenir la continuité du travail.

Les réponses antérieures sont transmises comme contexte de travail et non comme faits automatiquement validés. Le chercheur doit contrôler les contradictions, les changements de définition et les éléments qui n’ont pas encore été confirmés.

La conservation est limitée par le navigateur : elle ne constitue pas une base de données centralisée ni un mécanisme de sauvegarde pérenne.

## 5. Recherche documentaire et gestion des références

L’interface affiche les références communiquées par le serveur et propose des accès complémentaires à :
- PubMed ;
- Europe PMC ;
- Crossref ;
- OpenAlex ;
- l’Organisation mondiale de la Santé (OMS) ;
- l’Organisation des Nations Unies pour l’alimentation et l’agriculture (FAO).

Ces liens permettent à l’utilisateur de poursuivre lui-même la recherche. Ils ne signifient pas que toutes ces plateformes sont interrogées automatiquement par chaque requête.

### 5.1 Vérifications obligatoires avant citation

Chaque référence doit être contrôlée individuellement :
1. vérifier l’existence du document dans la base ou sur le site de l’éditeur ;
2. vérifier le titre exact, les auteurs, l’année et la revue ou l’organisme éditeur ;
3. vérifier le DOI ou l’identifiant documentaire et son adéquation au document ;
4. consulter au minimum le résumé et, lorsque nécessaire, le texte intégral ;
5. vérifier que la population, le pays, le contexte et le résultat cité correspondent réellement à la question ;
6. distinguer les résultats originaux, les revues, les protocoles, les registres d’essais et les documents institutionnels ;
7. ne pas attribuer à un article des données qui ne figurent pas dans la source consultée.

Une référence retournée par l’outil n’est pas automatiquement une référence validée. Une liste bibliographique générée ne constitue pas une revue systématique de la littérature.

### 5.2 Homonymies et pertinence

Les termes de recherche peuvent renvoyer à des homonymes ou à des documents hors sujet. Par exemple, une recherche sur « Niger » peut faire apparaître des résultats concernant *Aspergillus niger*, qui désigne un champignon et non le pays. L’utilisateur doit examiner le titre, le résumé, les mots-clés et le contenu avant de retenir une source.

## 6. Exigences de qualité scientifique

L’utilisation de l’ACSP doit respecter les principes suivants :

- **Traçabilité :** toute affirmation documentaire importante doit pouvoir être reliée à une source identifiable.
- **Absence de fabrication :** ne pas inventer des références, DOI, chiffres, résultats, auteurs ou textes réglementaires.
- **Transparence :** signaler les données manquantes, les limites d’accès et les incertitudes.
- **Pertinence :** retenir des sources adaptées à la population, au contexte géographique et à la question.
- **Cohérence :** assurer l’alignement entre problématique, question, objectifs, variables, méthode et analyse.
- **Prudence causale :** ne pas interpréter une association issue d’un devis observationnel comme une preuve de causalité.
- **Reproductibilité :** expliciter les définitions opérationnelles, les outils, les procédures de collecte et les méthodes d’analyse.
- **Éthique :** protéger les personnes, obtenir les autorisations requises et respecter le consentement ainsi que la confidentialité.

## 7. Limites et responsabilités

Les réponses générées peuvent comporter des erreurs, des omissions, des références incomplètes ou des interprétations inadaptées. La qualité dépend notamment de la précision du thème, du contexte transmis, des sources accessibles et de la vérification humaine.

L’ACSP :
- ne garantit pas l’exhaustivité d’une recherche documentaire ;
- ne remplace pas la lecture critique des articles ;
- ne calcule pas nécessairement une taille d’échantillon adaptée sans paramètres explicites et vérifiés ;
- ne remplace pas l’expertise d’un biostatisticien pour les analyses complexes ;
- ne délivre aucune autorisation éthique ou administrative ;
- ne garantit pas l’acceptation d’un protocole par une université, une revue ou un bailleur ;
- ne doit pas recevoir de données nominatives ou directement identifiantes sur les participants.

Le chercheur reste responsable du contenu final, de la véracité des références, des choix méthodologiques, des analyses et de la conformité éthique et réglementaire de son projet.

## 8. Guide d’utilisation

1. Ouvrir la page officielle de l’ACSP.
2. Saisir un thème suffisamment délimité.
3. Ajouter le contexte utile : pays, région, population, cadre, niveau d’étude et contraintes.
4. Sélectionner l’étape correspondant au besoin réel.
5. Lancer l’analyse.
6. Lire la réponse et examiner les références affichées.
7. Vérifier les informations dans les sources originales.
8. Conserver les éléments validés et corriger les éléments incertains.
9. Passer à l’étape suivante en maintenant le même thème lorsque cela est pertinent.
10. Faire relire le protocole par un encadreur et, selon le projet, par un méthodologiste, un statisticien et un comité d’éthique.

Il est recommandé de formuler un thème avec une population, un phénomène ou une exposition, et un contexte géographique lorsque ces éléments sont déjà connus. Un thème trop général doit d’abord être délimité avant la rédaction d’un protocole complet.

## 9. Contrôle technique et maintenance

### 9.1 Contrôles après une mise à jour

Après toute modification de l’interface ou du Worker :
- ouvrir la page publique et effectuer un rechargement forcé ;
- vérifier l’affichage sur ordinateur et téléphone ;
- tester l’envoi d’un thème ;
- tester chacune des sept étapes ;
- vérifier que l’étape affichée correspond à l’étape demandée ;
- vérifier l’affichage des réponses et des références ;
- vérifier la continuité du contexte entre deux étapes ;
- tester la copie de la réponse et la nouvelle analyse ;
- consulter les journaux du Worker en cas d’échec ;
- vérifier qu’aucun secret n’est exposé dans le dépôt public.

### 9.2 État de validation consigné

Au 25 décembre 2026 :
- le fichier d’interface `acsp.html` est présent sur la branche `main` ;
- la transmission du thème a été corrigée en ajoutant des champs de compatibilité dans la requête envoyée au Worker ;
- le contrôle de santé du Worker a précédemment indiqué le statut opérationnel et la version 7.0 ;
- un diagnostic a été obtenu à partir d’un thème de test ;
- l’utilisateur a indiqué que les tests étaient satisfaisants.

Cette consignation rapporte les contrôles et retours disponibles. Elle ne constitue pas un audit indépendant de sécurité, une validation exhaustive des sept parcours, une mesure de performance ou une certification scientifique.

### 9.3 Gestion des incidents

En cas d’échec :
1. noter l’heure, l’étape sélectionnée et le message d’erreur ;
2. vérifier que le thème a bien été saisi ;
3. recharger la page sans vider immédiatement l’historique local ;
4. contrôler la disponibilité de la route `/health` ;
5. consulter les journaux Cloudflare ;
6. vérifier la configuration CORS et les secrets côté serveur sans divulguer leur valeur ;
7. ne modifier qu’un composant à la fois et retester après chaque correction.

## 10. Protection des données et sécurité

Ne pas saisir dans l’ACSP de noms, numéros de téléphone, adresses, identifiants de dossiers, coordonnées précises ou autres informations permettant d’identifier un participant.

Les informations de contexte doivent être minimisées et anonymisées. Pour les projets impliquant des données sensibles, les procédures de collecte, de stockage, d’accès, de conservation et de suppression doivent être définies séparément dans le protocole et validées par les responsables compétents.

La clé API doit rester exclusivement dans les secrets du service côté serveur. Toute clé qui aurait été publiée ou partagée par erreur doit être révoquée et remplacée.

## 11. Gouvernance documentaire

La présente documentation décrit la version 7.0 telle qu’elle est connue au moment de sa rédaction. Toute évolution de l’interface, du Worker, du fournisseur de modèle, des bases documentaires ou du parcours méthodologique doit entraîner :
- une mise à jour du numéro de version si nécessaire ;
- une révision de la présente documentation ;
- une nouvelle série de tests ;
- une consignation de la date, des changements et des résultats des tests.

**Responsabilité institutionnelle :** ARSNH — Académie de Recherche en Nutrition Humaine.  
**Principe directeur :** la rigueur scientifique au service de la nutrition et de la santé des populations.

---

*Fin du document.*
