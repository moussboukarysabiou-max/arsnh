# ARSNH — Plan de validation de l’ACSP 7.0

**Version du document :** 1.1  
**Application concernée :** Assistant de Conception Scientifique de Protocoles (ACSP)  
**Institution :** Académie de Recherche en Nutrition Humaine (ARSNH)  
**Statut :** plan de contrôle ; les tests non consignés restent à exécuter

---

## 1. Objet du plan

Ce plan définit les vérifications nécessaires pour apprécier le fonctionnement, la continuité méthodologique, la qualité des réponses et les garanties minimales de sécurité de l’ACSP 7.0.

Il distingue trois niveaux de preuve :
- **fonctionnement observé :** un comportement a été constaté ;
- **retour d’utilisation :** l’utilisateur a indiqué que le résultat lui convenait ;
- **validation documentée :** un test défini a été exécuté, son résultat consigné et son critère d’acceptation vérifié.

Le diagnostic et l’amélioration du thème, première étape du parcours, ont reçu un retour utilisateur favorable. Cette fonction doit être préservée. Toute modification ultérieure devra être justifiée par une anomalie reproductible et accompagnée d’un test de non-régression.

## 2. État des connaissances au démarrage

| Élément | Observation disponible | Ce que cela ne démontre pas |
|---|---|---|
| Parcours en sept étapes | Les sept étapes sont présentées dans l’interface. | La qualité de chaque étape n’est pas automatiquement validée. |
| Diagnostic du thème | Retour utilisateur favorable. | Une validation exhaustive sur plusieurs thèmes n’est pas établie. |
| Mémoire de travail | Des réponses peuvent être conservées localement par thème et par étape. | Il ne s’agit pas d’une sauvegarde institutionnelle. |
| Disponibilité du service | Un contrôle de disponibilité a précédemment renvoyé un état opérationnel. | Cela ne valide pas toutes les demandes de génération. |
| Traitement des demandes | L’interface transmet les demandes au service applicatif. | Le traitement complet, la sécurité et la qualité de chaque réponse restent à tester. |
| Références documentaires | Des références et des accès documentaires peuvent être affichés. | Leur exactitude et leur pertinence doivent être vérifiées individuellement. |
| Sécurité du service | Les secrets sont prévus côté serveur. | Un audit du service et de sa configuration reste nécessaire. |

## 3. Conditions générales des tests

- Utiliser exclusivement des thèmes fictifs ou des informations publiques.
- Ne jamais saisir de données personnelles, de dossiers de participants ou de secrets techniques.
- Noter la date, l’appareil, le navigateur, l’étape et le résultat observé.
- Distinguer une erreur technique d’une réponse scientifiquement insuffisante.
- Ne pas conclure à la validation d’une fonction sur la base d’un seul exemple.
- Rejouer les tests pertinents après toute modification.

## 4. Tests fonctionnels des sept étapes

| Identifiant | Étape et scénario | Critère d’acceptation |
|---|---|---|
| F01 | Diagnostic d’un thème précis | Le diagnostic identifie les éléments pertinents, les limites et les améliorations possibles. |
| F02 | Diagnostic d’un thème trop large | Les ambiguïtés sont signalées et les propositions de délimitation n’inventent pas de données. |
| F03 | Thème comportant des accents et caractères français | Le thème est accepté et son suivi reste cohérent. |
| F04 | Construction du contexte et de la problématique | Le contexte, les connaissances, les lacunes, le problème et la justification sont distingués. |
| F05 | Contexte sans données locales disponibles | Les données manquantes sont signalées ; aucun chiffre local n’est fabriqué. |
| F06 | Formulation de la question et des objectifs | La question, l’objectif général et les objectifs spécifiques sont alignés. |
| F07 | Sujet descriptif | Aucune hypothèse artificielle n’est imposée. |
| F08 | Élaboration de la méthodologie | Le devis et les procédures sont cohérents avec les objectifs et les contraintes annoncées. |
| F09 | Proposition de taille d’échantillon | Les paramètres, hypothèses, formule et limites sont explicités ; aucune précision injustifiée n’est affichée. |
| F10 | Définition des variables | Les définitions opérationnelles, modalités, unités et outils sont précisés. |
| F11 | Utilisation d’un seuil ou d’une classification | La source est identifiable ou le seuil est clairement signalé comme devant être confirmé. |
| F12 | Élaboration du plan d’analyse | Les méthodes sont adaptées aux variables et au devis. |
| F13 | Données manquantes et conditions des tests | Les limites et les stratégies de traitement sont discutées. |
| F14 | Étude observationnelle | Aucune conclusion causale non justifiée n’est formulée. |
| F15 | Assemblage du protocole | Les différentes parties sont cohérentes entre elles. |
| F16 | Informations insuffisantes | Les éléments manquants sont signalés au lieu d’être inventés. |

## 5. Tests de continuité méthodologique

| Identifiant | Enchaînement ou situation | Critère d’acceptation |
|---|---|---|
| C01 | Étapes 1 puis 2 | Le thème clarifié est correctement repris dans la problématique. |
| C02 | Étapes 2 puis 3 | La problématique sert de base à la question et aux objectifs. |
| C03 | Étapes 3 puis 4 | Les objectifs orientent les choix méthodologiques. |
| C04 | Étapes 4 puis 5 | Les variables correspondent aux objectifs et aux procédures prévues. |
| C05 | Étapes 5 puis 6 | Le plan d’analyse correspond aux variables définies. |
| C06 | Étapes 6 puis 7 | Le protocole reprend les décisions méthodologiques retenues. |
| C07 | Correction d’une réponse antérieure | La correction est prise en compte et les contradictions sont signalées. |
| C08 | Changement de thème | Les éléments d’un ancien thème ne sont pas présentés comme appartenant au nouveau projet. |

Les réponses antérieures doivent rester des éléments de contexte à vérifier et non des faits automatiquement validés.

## 6. Contrôles de qualité scientifique

Pour chaque étape, examiner les points suivants :

- les affirmations factuelles importantes sont-elles sourcées ?
- les références existent-elles et correspondent-elles réellement au contenu cité ?
- les données locales sont-elles distinguées des données nationales ou internationales ?
- les définitions et seuils sont-ils justifiés ?
- les objectifs sont-ils observables et réalisables ?
- le devis répond-il à la question ?
- les méthodes statistiques sont-elles compatibles avec les variables et le plan d’étude ?
- les incertitudes et limites sont-elles explicites ?
- les associations sont-elles distinguées des relations causales ?
- aucun résultat, chiffre, auteur ou document n’est-il inventé ?

Une réponse fluide ou bien présentée ne constitue pas, à elle seule, une preuve de qualité scientifique.

## 7. Contrôles de sécurité, de confidentialité et de robustesse

Les contrôles suivants doivent être réalisés par une personne disposant de l’accès technique autorisé au service :

1. vérifier que les secrets du fournisseur restent exclusivement protégés côté serveur ;
2. limiter les origines autorisées aux domaines légitimes de l’application ;
3. contrôler les données reçues, leurs types, leur taille et leur longueur ;
4. prévoir une protection contre les abus et les requêtes répétées ;
5. vérifier que les erreurs ne divulguent aucun secret ni détail interne inutile ;
6. limiter les journaux et éviter d’y enregistrer des données personnelles ou confidentielles ;
7. documenter les données éventuellement transmises au fournisseur de modèle et les conditions applicables ;
8. distinguer les bases effectivement interrogées des simples liens de recherche proposés ;
9. vérifier que les références présentées comme récupérées ont réellement été obtenues ;
10. limiter les informations exposées par les contrôles publics de disponibilité.

Le résultat positif d’un contrôle de disponibilité ne remplace aucun de ces contrôles.

## 8. Contrôles de l’expérience utilisateur

Vérifier sur ordinateur et téléphone :
- la lisibilité des intitulés et des réponses ;
- la compréhension du choix des sept étapes ;
- la visibilité des messages d’attente et d’erreur ;
- la présentation des références et l’ouverture des liens ;
- la copie d’une réponse ;
- le démarrage d’une nouvelle analyse ;
- la conservation et la séparation des historiques ;
- le comportement lorsque le stockage local est indisponible ou contient des données incorrectes.

La mémoire locale doit être présentée comme une facilité de travail, jamais comme un archivage sécurisé.

## 9. Fiche de consignation

Pour chaque test, renseigner :

- Identifiant du test :
- Date et heure :
- Version testée :
- Appareil et navigateur :
- Thème fictif utilisé :
- Étape sélectionnée :
- Résultat attendu :
- Résultat observé :
- Décision : conforme / non conforme / non exécuté :
- Anomalie constatée :
- Mesure corrective :
- Résultat du nouveau test :
- Personne ayant réalisé le contrôle :

## 10. Règles de non-régression

- Préserver le diagnostic du thème tant qu’aucune anomalie reproductible ne justifie une intervention.
- Définir le problème avant toute correction.
- Ne modifier qu’un élément à la fois lorsque cela est possible.
- Tester d’abord le cas à l’origine de la correction.
- Rejouer les tests des fonctions voisines susceptibles d’être affectées.
- Vérifier le résultat sur ordinateur et téléphone.
- Conserver la trace des changements et des résultats.
- En cas de régression, revenir à une version stable plutôt que multiplier les corrections non vérifiées.

## 11. Conditions de validation finale

L’ACSP 7.0 pourra être déclarée validée dans le périmètre testé lorsque :
- les sept étapes auront été testées et les résultats consignés ;
- les principaux enchaînements méthodologiques auront été vérifiés ;
- la qualité des références aura fait l’objet de contrôles documentés ;
- les contrôles de sécurité du service auront été réalisés ;
- la confidentialité et les limites de la mémoire locale auront été vérifiées ;
- les essais sur ordinateur et téléphone auront été effectués ;
- les anomalies bloquantes auront été corrigées et retestées ;
- la documentation et le manuel auront été harmonisés avec la version effectivement disponible.

**État à la date de révision :** le plan de validation est défini. Les tests qui ne disposent pas d’un résultat consigné et l’audit technique du service ne doivent pas être considérés comme réalisés.

---

**ARSNH — Académie de Recherche en Nutrition Humaine**  
*La rigueur scientifique au service de la nutrition et de la santé des populations.*

*Fin du plan de validation.*
