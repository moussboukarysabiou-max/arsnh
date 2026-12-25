# ARSNH — Documentation de référence de l’ACSP 7.0

**Dénomination :** Assistant de Conception Scientifique de Protocoles  
**Institution porteuse :** Académie de Recherche en Nutrition Humaine (ARSNH)  
**Version :** 7.0  
**Date de révision :** 26 décembre 2026  
**Statut :** documentation institutionnelle de référence

---

## 1. Présentation et finalité

L’Assistant de Conception Scientifique de Protocoles (ACSP) est un outil numérique d’accompagnement méthodologique développé dans le cadre des activités de l’ARSNH. Il vise à aider les étudiants, chercheurs et professionnels à structurer progressivement une idée de recherche et à préparer les différentes composantes d’un protocole scientifique.

Son parcours couvre la clarification du thème, la construction de la problématique, la formulation des objectifs, le choix méthodologique, la définition des variables, la préparation du plan d’analyse et l’assemblage du protocole.

**Devise de l’ARSNH :** « La rigueur scientifique au service de la nutrition et de la santé des populations. »

L’ACSP est un outil d’aide à la réflexion et à la rédaction. Il ne remplace ni l’encadrement scientifique, ni l’expertise méthodologique ou statistique, ni l’évaluation éthique, ni les autorités académiques et réglementaires.

## 2. Principes de conception

L’ACSP repose sur les principes suivants :

- **Progressivité :** organiser le travail en étapes complémentaires, de la formulation initiale du sujet jusqu’au protocole.
- **Cohérence méthodologique :** rechercher l’alignement entre le problème, la question, les objectifs, les variables, les méthodes et l’analyse.
- **Traçabilité scientifique :** encourager la vérification des affirmations et des références dans leurs sources originales.
- **Transparence :** signaler les informations manquantes, les incertitudes et les limites plutôt que les combler par des suppositions.
- **Responsabilité humaine :** laisser au chercheur et à son encadrement la décision finale sur les choix scientifiques.
- **Protection des personnes :** éviter toute saisie de données personnelles ou directement identifiantes.

## 3. Architecture fonctionnelle générale

L’ACSP comprend une interface de travail accessible en ligne et un service applicatif chargé de traiter les demandes. L’utilisateur renseigne un thème, sélectionne une étape et peut ajouter des informations contextuelles. La demande est transmise au service de traitement, qui renvoie une réponse destinée à être consultée dans l’interface.

L’architecture distingue donc l’interface utilisée par le chercheur et le traitement réalisé côté serveur. Les paramètres sensibles nécessaires au fonctionnement du service doivent rester protégés côté serveur et ne doivent jamais être publiés dans une page accessible au public.

### 3.1 Fonctions présentées à l’utilisateur

Le parcours de travail comprend :
- la saisie d’un thème ou d’une idée de recherche ;
- le choix parmi sept étapes méthodologiques ;
- l’ajout d’informations de contexte ;
- l’affichage de la réponse produite ;
- la présentation de références lorsque le service en retourne ;
- des accès complémentaires à des ressources documentaires ;
- la copie d’une réponse ;
- le démarrage d’une nouvelle analyse ;
- une mémoire de travail locale organisée autour du thème et des étapes.

La mémoire locale dépend du navigateur et de l’appareil utilisés. Elle ne constitue ni une sauvegarde institutionnelle, ni un dossier sécurisé, ni un système de gestion des données de recherche. Elle peut être perdue lors de la suppression des données du navigateur ou d’un changement d’appareil.

### 3.2 Service de traitement et disponibilité

Le fonctionnement opérationnel repose sur un service applicatif côté serveur et un fournisseur de modèle génératif. Un contrôle de disponibilité du service a précédemment renvoyé un état opérationnel et indiqué que la configuration du fournisseur était présente.

Ce contrôle technique ne démontre pas, à lui seul, que toutes les demandes sont correctement traitées, que les recherches documentaires sont exhaustives, ni que les réponses et références sont scientifiquement exactes. Ces dimensions nécessitent des tests fonctionnels et une vérification humaine.

## 4. Parcours méthodologique en sept étapes

| Étape | Intitulé | Résultat de travail attendu |
|---|---|---|
| 1 | Diagnostic et amélioration du thème | Un thème clarifié, délimité et accompagné de points à préciser. |
| 2 | Contexte, justification et problématique | Un raisonnement structuré distinguant contexte, connaissances, lacunes et problème de recherche. |
| 3 | Question, hypothèses et objectifs | Une question précise, des objectifs alignés et des hypothèses uniquement lorsqu’elles sont justifiées. |
| 4 | Construction de la méthodologie | Un devis et des procédures cohérents avec les objectifs et les contraintes de l’étude. |
| 5 | Variables, indicateurs et outils de mesure | Des définitions opérationnelles, modalités, unités et outils clairement spécifiés. |
| 6 | Plan d’analyse statistique | Une stratégie d’analyse correspondant aux objectifs, aux variables et au plan d’étude. |
| 7 | Élaboration du protocole complet | Un document assemblé, cohérent et prêt à être soumis à la relecture scientifique. |

Les étapes constituent un parcours logique, mais non irréversible. Une décision prise à une étape ultérieure peut nécessiter de reprendre une étape antérieure. Le chercheur doit donc conserver la maîtrise des versions et des décisions validées.

## 5. Continuité entre les étapes

La mémoire de travail locale peut conserver les réponses produites pour un même thème et transmettre certains éléments antérieurs comme contexte lors d’une nouvelle demande.

Cette continuité facilite le suivi du raisonnement, mais elle ne transforme pas les réponses précédentes en faits validés. Le chercheur doit contrôler les définitions, les chiffres, les références, les choix méthodologiques et les éventuelles contradictions.

Il est recommandé de maintenir une formulation stable du thème, de signaler explicitement toute modification importante et de conserver séparément une copie des éléments scientifiquement validés.

## 6. Recherche documentaire et références

L’ACSP peut présenter des références retournées par son service et proposer des accès complémentaires à des ressources telles que PubMed, Europe PMC, Crossref, OpenAlex, l’Organisation mondiale de la Santé et la FAO.

Il convient de distinguer :
- les bases ou services effectivement interrogés lors d’une demande ;
- les références effectivement récupérées ;
- les liens de recherche proposés pour approfondir le travail ;
- les documents que l’utilisateur a lui-même consultés et vérifiés.

La présence d’un lien vers une plateforme ne signifie pas que celle-ci a été interrogée automatiquement pour chaque analyse. De même, une référence affichée n’est pas automatiquement validée.

### 6.1 Vérification d’une référence

Avant toute citation dans un travail scientifique, vérifier :
1. l’existence du document dans une base fiable ou sur le site de l’éditeur ;
2. le titre, les auteurs, l’année et la source de publication ;
3. le DOI ou l’identifiant documentaire, lorsqu’il existe ;
4. le type de document : article original, revue, protocole, rapport, recommandation ou registre ;
5. la correspondance entre le contenu de la source et l’affirmation à soutenir ;
6. la population, le contexte géographique, la période et les résultats concernés.

Une recherche documentaire générée ne constitue pas automatiquement une revue systématique ou exhaustive. Les résultats doivent être sélectionnés selon une stratégie explicite et adaptée à la question.

### 6.2 Pertinence et homonymies

Les mots-clés peuvent produire des résultats ambigus ou hors sujet. Une recherche contenant le terme « Niger » peut, par exemple, retourner des documents relatifs à *Aspergillus niger*, un champignon, et non au pays. Le titre, le résumé, les mots-clés et le contenu doivent être examinés avant de retenir une source.

## 7. Exigences scientifiques et méthodologiques

Toute utilisation de l’ACSP doit respecter les exigences suivantes :

- ne pas inventer de références, DOI, auteurs, statistiques, résultats ou textes réglementaires ;
- distinguer les faits établis, les hypothèses, les propositions et les informations à confirmer ;
- adapter les sources à la population, au contexte et à la question étudiée ;
- définir les concepts et les variables de manière opérationnelle ;
- justifier les seuils, classifications et outils de mesure par des références appropriées ;
- choisir le devis et les méthodes d’analyse en fonction des objectifs ;
- vérifier les conditions d’application des tests statistiques ;
- présenter les estimations avec leurs incertitudes lorsque cela est pertinent ;
- ne pas interpréter une association observationnelle comme une preuve de causalité ;
- documenter les procédures de collecte, de gestion et d’analyse des données ;
- respecter les autorisations, le consentement et les exigences de confidentialité.

## 8. Limites et responsabilités

Les réponses générées peuvent comporter des erreurs, des omissions, des références incomplètes ou des propositions inadaptées au contexte. Leur qualité dépend notamment de la précision des informations fournies, des ressources accessibles et de la vérification effectuée par l’utilisateur.

L’ACSP :
- ne garantit pas l’exhaustivité d’une recherche documentaire ;
- ne remplace pas la lecture critique des sources originales ;
- ne garantit pas la pertinence d’un calcul d’échantillon lorsque les paramètres sont absents ou mal définis ;
- ne remplace pas l’expertise d’un méthodologiste ou d’un biostatisticien ;
- ne délivre aucune autorisation administrative ou éthique ;
- ne garantit pas l’acceptation d’un protocole par une université, une revue ou un bailleur ;
- ne doit pas recevoir de données directement identifiantes sur les participants.

Le chercheur demeure responsable du protocole final, de l’exactitude des références, des choix méthodologiques, des analyses, des autorisations et du respect des règles éthiques applicables.

## 9. Utilisation institutionnelle recommandée

Pour un usage rigoureux, il est recommandé de :
1. commencer par un thème suffisamment précis ;
2. fournir uniquement le contexte utile et non confidentiel ;
3. avancer étape par étape ;
4. examiner les propositions plutôt que les accepter automatiquement ;
5. vérifier les références dans les sources originales ;
6. conserver une trace des décisions validées ;
7. faire relire les choix méthodologiques importants ;
8. soumettre le protocole final aux procédures académiques et éthiques applicables.

## 10. Protection des données et sécurité

Aucun nom, numéro de téléphone, adresse, identifiant de dossier, coordonnées précises ou autre donnée permettant d’identifier directement un participant ne doit être saisi dans l’ACSP.

Les informations transmises doivent être limitées au strict nécessaire et anonymisées lorsque cela suffit. Les projets impliquant des données sensibles doivent disposer de procédures distinctes et approuvées pour la collecte, le stockage, les accès, la conservation et la suppression.

Les secrets techniques nécessaires au fonctionnement du service doivent rester protégés côté serveur. Toute exposition accidentelle d’un secret doit conduire à sa révocation et à son remplacement.

## 11. Maintenance, contrôle qualité et gouvernance

Toute évolution importante de l’interface, du service de traitement, du fournisseur de modèle ou des ressources documentaires doit être suivie d’une vérification adaptée.

Les contrôles doivent couvrir :
- le fonctionnement des sept étapes ;
- la continuité du contexte ;
- la qualité de l’affichage des réponses et des références ;
- la gestion des erreurs ;
- la protection des données ;
- le comportement sur ordinateur et téléphone ;
- la non-régression du diagnostic du thème.

La disponibilité technique d’un service ne suffit pas à établir sa qualité scientifique. Les résultats des tests doivent être consignés et les limites clairement signalées.

**Responsabilité institutionnelle :** ARSNH — Académie de Recherche en Nutrition Humaine.  
**Principe directeur :** la rigueur scientifique au service de la nutrition et de la santé des populations.

---

*Fin de la documentation de référence.*
