# ARSNH — Cahier des charges de l'espace personnel du chercheur

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** conception fonctionnelle et technique — aucune migration appliquée.

## 1. Constat sur l'existant

L'inspection du dépôt montre déjà :
- `recherche-scientifique.html` : outil de recherche documentaire dans des sources scientifiques externes. Il affiche des résultats de recherche, mais sa présence ne démontre pas l'existence d'une bibliothèque personnelle synchronisée au compte.
- `acsp.html` : assistant de conception de protocoles, avec saisie d'une idée et accompagnement méthodologique. Il s'agit d'un outil distinct d'un gestionnaire durable de projets.
- `skills.html` : présentation des compétences scientifiques ARSNH.
- `index.html` : navigation institutionnelle.

**Conclusion :** l'espace chercheur doit relier ces outils sans les remplacer. Il ne faut pas prétendre que les projets, versions, commentaires ou bibliographies personnelles sont déjà persistés tant que le schéma et les parcours ne l'ont pas confirmé.

## 2. Objectif général

Offrir à chaque chercheur un espace privé permettant de structurer, documenter, suivre et partager de manière contrôlée ses travaux de recherche, de l'idée initiale à la préparation d'un manuscrit.

L'espace ne certifie pas la qualité scientifique d'un travail et ne remplace ni l'encadreur, ni le comité d'éthique, ni les autorités réglementaires.

## 3. Modules fonctionnels

### 3.1 Tableau de bord chercheur
- Projets actifs, en préparation, en pause et archivés.
- Tâches et échéances.
- Derniers documents modifiés.
- Commentaires et demandes de retour.
- Alertes de complétude du dossier.
- Activité récente et historique des modifications.

Chaque indicateur doit être calculé à partir de données persistées et autorisées. Un compteur indisponible ne doit pas être remplacé par zéro.

### 3.2 Fiche projet
Champs :
- Identifiant interne unique et titre.
- Résumé et mots-clés.
- Domaine scientifique et type d'étude.
- Pays, région et zone d'étude (sans géolocalisation personnelle inutile).
- Problématique, question de recherche et justification.
- Objectif général, objectifs spécifiques et hypothèses.
- Population cible, critères d'inclusion et d'exclusion.
- Promoteur institutionnel, équipe et encadreur si ces informations sont confirmées.
- Dates prévisionnelles, statut et niveau de confidentialité.

Statuts proposés : idée, cadrage, protocole en rédaction, en revue, autorisé, collecte, analyse, rédaction, terminé, archivé. Le statut « autorisé » ne peut être attribué que sur preuve de validation appropriée.

### 3.3 Constructeur de protocole
Sections structurées :
1. Titre et résumé.
2. Contexte et justification.
3. Problématique.
4. Question de recherche.
5. Objectifs et hypothèses.
6. Cadre conceptuel.
7. Méthodes et devis.
8. Cadre et période d'étude.
9. Population et échantillonnage.
10. Variables et définitions opérationnelles.
11. Outils et procédures de collecte.
12. Assurance qualité.
13. Plan d'analyse statistique.
14. Considérations éthiques.
15. Limites anticipées.
16. Chronogramme et budget prévisionnel.
17. Références bibliographiques.

L'ACSP peut aider à préparer certaines sections. L'utilisateur doit pouvoir transférer ou joindre explicitement le résultat à un projet. Aucun transfert implicite ni écrasement automatique de document.

### 3.4 Calcul et justification de l'échantillon
- Choix du paramètre selon le devis : proportion, moyenne, comparaison, corrélation ou autre méthode documentée.
- Formule et hypothèses affichées.
- Niveau de confiance, précision, puissance, effet attendu, design effect et non-réponse selon le cas.
- Résultat brut et ajusté.
- Référence méthodologique et limites.
- Possibilité d'enregistrer les paramètres et le résultat dans le dossier.

Ne jamais proposer une formule unique pour tous les plans d'étude. Les calculs doivent être vérifiés et leur domaine de validité indiqué.

### 3.5 Dictionnaire des variables
Pour chaque variable :
- Nom technique et libellé.
- Définition opérationnelle.
- Type, unité et modalités.
- Valeurs autorisées et codes des valeurs manquantes.
- Rôle analytique (exposition, résultat, confusion, description).
- Source ou instrument de mesure.
- Règle de dérivation et formule si variable calculée.
- Version et date d'effet.

Exports envisagés : CSV et XLSX. Les données individuelles de participants ne sont pas stockées dans le dictionnaire.

### 3.6 Plan d'analyse statistique
- Population d'analyse et critères d'exclusion.
- Description des variables.
- Méthodes pour chaque objectif.
- Vérification des hypothèses des tests.
- Gestion des données manquantes.
- Facteurs de confusion et stratégie d'ajustement.
- Analyses de sensibilité.
- Seuil alpha, intervalles de confiance et tailles d'effet.
- Logiciel et version prévus.

L'outil doit signaler les incohérences entre objectifs, variables, hypothèses et méthodes sans inventer de résultats.

### 3.7 Bibliothèque de références du projet
- Ajout depuis ARSNH Search ou saisie manuelle contrôlée.
- DOI, PMID, PMCID, auteurs, titre, revue, année et URL lorsque disponibles.
- Détection de doublons par DOI/identifiants puis rapprochement prudent.
- Dossiers et annotations personnelles.
- Export RIS, BibTeX et CSV lorsque les métadonnées sont suffisantes.
- Marquage des métadonnées incomplètes.

Ne jamais générer un DOI, une référence ou un auteur absent de la source. Conserver l'identifiant et la provenance de chaque notice.

### 3.8 Documents et versions
- Types : protocole, questionnaire, consentement, dictionnaire, plan d'analyse, rapport, manuscrit et annexes.
- Version, auteur, date, commentaire de modification et statut.
- Historique consultable.
- Téléchargement soumis aux permissions.
- Taille et formats autorisés configurés côté serveur.
- Pas d'écrasement silencieux : toute nouvelle version est une nouvelle entrée.

### 3.9 Encadrement et collaboration
- Invitation nominative par le propriétaire ou un responsable habilité.
- Rôles de projet : propriétaire, cochercheur, encadreur, lecteur.
- Accès limité au projet explicitement partagé.
- Commentaires liés à une section ou une version.
- Décisions et réponses traçables.
- Révocation de l'accès et journalisation.

Aucun projet n'est public par défaut. Un rôle global de formateur ne donne pas automatiquement accès à tous les projets.

### 3.10 Journal scientifique
- Décisions méthodologiques.
- Changements d'objectifs ou de critères.
- Justification des modifications.
- Date et auteur.
- Référence à la version concernée.

Ce journal aide à documenter les choix; il ne doit pas être modifiable par les autres membres sans autorisation.

## 4. Architecture de données indicative à confronter à Supabase

Les noms ci-dessous sont des propositions conceptuelles, pas des tables à créer immédiatement.

| Entité logique | Contenu principal |
|---|---|
| research_projects | Propriétaire, titre, résumé, statut, confidentialité |
| research_project_members | Projet, utilisateur, rôle et état de l'accès |
| research_project_sections | Sections structurées et contenu courant |
| research_document_versions | Métadonnées de versions et emplacement de fichier |
| research_references | Notice bibliographique et provenance |
| research_project_references | Association projet–référence |
| research_variables | Dictionnaire des variables |
| research_analysis_plans | Méthodes, objectifs et décisions analytiques |
| research_comments | Commentaires et auteur |
| research_activity_log | Événements de suivi non secrets |

Avant toute création, comparer avec les tables existantes, les conventions de nommage, les identifiants utilisateurs et les politiques RLS. Réutiliser les tables existantes si elles remplissent déjà le besoin.

## 5. Sécurité et confidentialité

- RLS activée et testée sur chaque table exposée.
- Vérification côté serveur de l'appartenance au projet et du rôle du membre.
- Le propriétaire peut gérer les membres selon les règles définies.
- Un lecteur ne peut ni modifier ni inviter.
- Un encadreur ne voit que les projets auxquels il est explicitement associé.
- Les URL de fichiers privés sont signées et à durée limitée.
- Les secrets restent côté serveur.
- Journal d'audit sans mot de passe, token, contenu de consentement ou données sensibles inutiles.
- Export et suppression soumis aux règles de conservation et obligations applicables.
- Séparation stricte entre données de recherche pseudonymisées et identité des participants.

## 6. Protection des participants et gouvernance des données

Avant la collecte :
- Définir la finalité et la base légitime du traitement.
- Déterminer les autorisations éthiques et administratives nécessaires.
- Prévoir information et consentement lorsque requis.
- Minimiser les données personnelles collectées.
- Définir accès, durée de conservation, sauvegarde et procédure d'incident.
- Documenter anonymisation ou pseudonymisation.
- Ne jamais téléverser de données directement identifiantes dans un espace collaboratif sans cadre et protection appropriés.

L'ARSNH doit afficher clairement que l'outil de gestion de projet n'est pas un comité d'éthique et ne délivre aucune autorisation réglementaire.

## 7. Parcours utilisateur cible

1. Connexion au compte ARSNH.
2. Ouverture de l'espace chercheur si l'autorisation est active.
3. Création d'un projet privé.
4. Rédaction de la fiche et des sections du protocole.
5. Appui facultatif de l'ACSP.
6. Enregistrement du calcul d'échantillon, du dictionnaire et du plan d'analyse.
7. Ajout de références issues de la recherche documentaire.
8. Dépôt de documents versionnés.
9. Invitation de collaborateurs autorisés.
10. Revue, commentaires et décisions.
11. Clôture ou archivage du projet avec historique conservé selon la politique.

## 8. Critères de recette

### Accès
- Un utilisateur non connecté ne peut pas lire un projet privé.
- Un chercheur A ne peut pas lire ou modifier le projet privé de B.
- Un membre révoqué perd l'accès.
- Un lecteur ne peut pas modifier.
- Un encadreur non invité n'accède pas au projet.

### Intégrité
- Les versions antérieures restent accessibles aux personnes autorisées.
- Les références conservent leur provenance.
- Les exports correspondent aux données visibles par le demandeur.
- Les changements de statut sont autorisés et tracés.
- Les calculs enregistrent leurs hypothèses et paramètres.

### Expérience
- Interface en français, cohérente avec l'identité ARSNH.
- Utilisable sur téléphone et ordinateur.
- Sauvegarde explicite et indication de l'état d'enregistrement.
- Messages clairs en cas d'erreur, d'accès refusé ou de session expirée.
- Aucun faux indicateur de progression ou de validation.

## 9. Déploiement progressif recommandé

**Lot 1 — Projet privé et fiche de projet**
Création, modification, consultation, archivage et contrôle d'accès.

**Lot 2 — Protocole et versions**
Sections structurées, sauvegarde, historique des versions.

**Lot 3 — Références**
Ajout contrôlé depuis ARSNH Search, dédoublonnage et export.

**Lot 4 — Variables et plan d'analyse**
Dictionnaire et méthodes analytiques documentées.

**Lot 5 — Collaboration**
Membres, encadrement, commentaires et révocation.

**Lot 6 — Intégrations**
ACSP, laboratoire de données, notifications et exports.

Chaque lot doit être livré et testé avant le suivant. Aucun changement de schéma de production avant revue des résultats du diagnostic Supabase et préparation d'une migration réversible.

## 10. Décision de conception

L'espace chercheur est un gestionnaire de projets scientifiques privé. ARSNH Search reste l'outil de recherche documentaire; l'ACSP reste l'assistant de conception méthodologique; le laboratoire reste l'outil d'analyse. L'espace chercheur orchestre ces outils et conserve les éléments de travail du projet.
