# ARSNH — Plan de validation fonctionnelle et technique de l’ACSP 7.0

**Version du document :** 1.0  
**Statut :** Plan de contrôle — les tests restent à exécuter et à consigner  
**Application :** ACSP 7.0  
**Interface :** https://moussboukarysabiou-max.github.io/arsnh/acsp.html  
**API :** https://arsnh-acsp-api.moussboukarysabiou.workers.dev

---

## 1. Objet

Ce document définit les contrôles nécessaires avant de déclarer l’ACSP 7.0 pleinement validé. Il distingue les éléments observés dans l’interface, les retours d’utilisation et les tests qui restent à effectuer.

Le diagnostic du thème (étape 1) est conservé comme fonctionnalité de référence : l’utilisateur a indiqué que ses résultats étaient satisfaisants. Cette appréciation est prise en compte, mais ne remplace pas une série de tests documentés.

Aucune modification ne doit dégrader cette étape sans justification, sauvegarde et test de non-régression.

## 2. État initial connu

| Élément | État documenté | Limite |
|---|---|---|
| Interface `acsp.html` | Présente sur la branche `main` | Une présence dans le dépôt ne prouve pas tous les comportements |
| Sept étapes | Les sept options figurent dans le formulaire | Chaque étape doit être testée avec des cas adaptés |
| Diagnostic du thème | Retour utilisateur favorable | Résultats et cas de test non archivés comme procès-verbal |
| Mémoire de travail | Réponses stockées dans le navigateur par thème | Ce stockage n’est pas une sauvegarde institutionnelle |
| Endpoint `/health` | Réponse HTTP 200 et statut opérationnel observés | Ne valide ni le traitement POST ni la qualité scientifique |
| Endpoint `/api/assist` | Appelé par l’interface | Test complet indépendant non consigné |
| Worker Cloudflare | Code source non audité dans le cadre du présent contrôle | CORS, validation serveur, journaux, conservation et traitement Gemini à vérifier |

## 3. Matrice de tests fonctionnels

Chaque test doit être exécuté avec des données fictives, sans donnée personnelle ni information confidentielle. Consigner la date, le navigateur, l’étape, le résultat attendu, le résultat observé et la décision.

| ID | Étape | Cas de test | Critère d’acceptation |
|---|---|---|---|
| F01 | 1 — Diagnostic | Thème précis, population et contexte définis | Diagnostic argumenté, limites et reformulations pertinentes |
| F02 | 1 — Diagnostic | Thème trop large | L’outil identifie les ambiguïtés et propose une délimitation sans inventer de données |
| F03 | 1 — Diagnostic | Thème avec accents et caractères français | Le thème est accepté et son historique est retrouvé de manière cohérente |
| F04 | 2 — Problématique | Thème retenu et contexte documenté | Contexte, lacune, problème et justification sont distingués |
| F05 | 2 — Problématique | Données locales absentes | L’outil signale les informations manquantes au lieu de fabriquer des chiffres |
| F06 | 3 — Objectifs | Question et objectifs | Question, objectif général et objectifs spécifiques sont alignés |
| F07 | 3 — Objectifs | Étude descriptive | Aucune hypothèse artificielle n’est imposée |
| F08 | 4 — Méthodologie | Devis et population définis | Méthode cohérente avec les objectifs et limites explicitées |
| F09 | 4 — Méthodologie | Taille d’échantillon | Les paramètres, hypothèses et formule sont explicités ; aucun effectif n’est présenté comme certain sans données suffisantes |
| F10 | 5 — Variables | Variables et indicateurs | Définitions opérationnelles, modalités, unités et outils sont précisés |
| F11 | 5 — Variables | Seuil ou classification | Toute valeur seuil est accompagnée d’une source vérifiable ou signalée comme à confirmer |
| F12 | 6 — Analyse | Variables qualitatives et quantitatives | Méthodes adaptées aux types de variables et au plan d’étude |
| F13 | 6 — Analyse | Données manquantes et hypothèses des tests | Stratégie de traitement et conditions d’application discutées |
| F14 | 6 — Analyse | Étude observationnelle | Pas de conclusion causale non justifiée |
| F15 | 7 — Protocole | Assemblage des étapes précédentes | Absence de contradiction entre question, objectifs, méthode, variables et analyse |
| F16 | 7 — Protocole | Informations incomplètes | Les éléments manquants sont signalés ; aucun résultat ou détail de terrain n’est inventé |

## 4. Tests transversaux de continuité

| ID | Contrôle | Critère d’acceptation |
|---|---|---|
| C01 | Enchaîner les étapes 1 et 2 avec le même thème | Le contexte précédent est correctement pris en compte |
| C02 | Enchaîner les étapes 2 et 3 | La problématique retenue sert de base à la question |
| C03 | Enchaîner les étapes 3 et 4 | Les objectifs guident le choix méthodologique |
| C04 | Enchaîner les étapes 4 et 5 | Les variables correspondent aux objectifs et à la méthode |
| C05 | Enchaîner les étapes 5 et 6 | Le plan d’analyse correspond aux variables réellement prévues |
| C06 | Enchaîner les étapes 6 et 7 | Le protocole final reprend les décisions validées |
| C07 | Corriger une réponse antérieure | La correction est signalée et les contradictions sont résolues |
| C08 | Changer de thème | Les réponses d’un autre thème ne sont pas injectées dans le nouveau projet |

Les réponses antérieures doivent être traitées comme un contexte de travail, jamais comme des faits automatiquement validés.

## 5. Contrôles de sécurité et de robustesse de l’interface

### 5.1 Liens bibliographiques

Avant d’insérer une URL reçue du serveur dans un lien cliquable, vérifier qu’elle est analysable et que son protocole est strictement `https:` ou `http:`. Toute autre valeur doit être affichée comme texte non cliquable ou ignorée.

Les liens doivent conserver `rel="noopener noreferrer"` lorsqu’ils s’ouvrent dans un nouvel onglet.

### 5.2 Normalisation du thème

La fonction de normalisation doit supprimer correctement les signes diacritiques Unicode après normalisation NFD. Le test doit inclure notamment : « diversité alimentaire », « étude mère-enfant » et « Niger ».

Résultat attendu : deux variantes qui ne diffèrent que par les accents doivent conduire à une clé d’historique cohérente, sans fusionner des thèmes réellement différents.

### 5.3 Contrat de réponse du serveur

Le format exact de réponse du Worker doit être documenté. Le contrôle de l’étape renvoyée ne doit pas se contenter de remplacer une valeur absente par l’étape demandée : l’étape réellement traitée doit pouvoir être vérifiée selon le contrat serveur.

Aucune modification de ce contrôle ne doit être déployée avant examen du Worker, afin d’éviter de bloquer une intégration qui utilise un format de réponse différent.

### 5.4 Stockage local

Vérifier :
- le comportement lorsque `localStorage` est indisponible ;
- la gestion d’un historique JSON corrompu ;
- la limite de taille des réponses stockées ;
- la séparation des historiques par thème ;
- l’information donnée à l’utilisateur sur la conservation locale ;
- la possibilité de supprimer les données de travail, à prévoir si elle n’existe pas.

Ne jamais qualifier ce stockage de sauvegarde sécurisée ou institutionnelle.

## 6. Contrôles indispensables du Worker Cloudflare

Ces contrôles nécessitent l’accès au code source du Worker et à sa configuration, sans communiquer de secrets :

1. CORS : limiter les origines autorisées au site légitime et gérer les requêtes OPTIONS.
2. Secrets : vérifier que la clé Gemini est uniquement stockée dans les secrets d’environnement.
3. Validation : contrôler les champs, types, longueurs et valeurs autorisées reçus par POST.
4. Limitation : prévoir une protection contre les abus, les requêtes répétées et les coûts inattendus.
5. Erreurs : ne pas renvoyer de secrets, traces internes ou détails de configuration au navigateur.
6. Journaux : éviter l’enregistrement de données personnelles, de prompts sensibles et de clés.
7. Fournisseur : documenter les données transmises à Gemini et les conditions de conservation applicables.
8. Sources : distinguer les bases réellement interrogées des liens de recherche simplement proposés.
9. Références : ne retourner comme références consultées que des documents effectivement obtenus et identifiables.
10. Santé : réduire les informations publiques de `/health` au strict nécessaire.

Le statut HTTP 200 de `/health` ne suffit pas à valider ces contrôles.

## 7. Règles de non-régression

- Ne pas modifier le diagnostic du thème sans anomalie reproductible.
- Avant chaque modification, conserver la version antérieure du fichier.
- Modifier un composant à la fois.
- Tester le cas qui motivait la correction.
- Rejouer les tests F01 à F16 et les tests transversaux pertinents.
- Vérifier les navigateurs ordinateur et mobile.
- Consigner le commit et le résultat des contrôles.
- En cas d’échec, revenir à la version stable plutôt que multiplier les corrections non vérifiées.

## 8. Fiche de consignation des tests

Pour chaque test, compléter les champs suivants :

- Identifiant du test :
- Date et heure :
- Version / commit :
- Navigateur et appareil :
- Thème fictif utilisé :
- Étape sélectionnée :
- Résultat attendu :
- Résultat observé :
- Conforme : oui / non / non exécuté :
- Anomalie :
- Action corrective :
- Test de non-régression :
- Responsable du contrôle :

## 9. Conditions de validation finale

L’ACSP 7.0 ne pourra être déclarée entièrement validée qu’après :

- exécution et consignation des tests des sept étapes ;
- vérification de la continuité méthodologique ;
- audit du code Worker et de sa configuration de sécurité ;
- validation du traitement des références ;
- vérification de la confidentialité et de la politique de données ;
- tests sur ordinateur et mobile ;
- résolution des anomalies bloquantes ;
- mise à jour cohérente de la documentation technique et du manuel utilisateur.

**État à la rédaction :** plan de validation préparé ; tests complets et audit du Worker non encore attestés.

---

**ARSNH — Académie de Recherche en Nutrition Humaine**  
*La rigueur scientifique au service de la nutrition et de la santé des populations.*
