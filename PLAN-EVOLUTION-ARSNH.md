# ARSNH — Plan directeur d’évolution de la plateforme

**Version :** 1.0  
**Date :** 22 décembre 2026  
**Dépôt :** `moussboukarysabiou-max/arsnh`  
**Principe directeur :** enrichir l’existant sans supprimer ni dégrader les fonctions déjà utilisées.

## 1. Règles de développement

1. Auditer les fichiers, les tables, les politiques RLS, les fonctions SQL et les parcours réellement présents avant toute modification.
2. Distinguer systématiquement : **existant vérifié**, **existant à tester**, **fonction à développer**.
3. Ne jamais exposer une clé secrète dans le navigateur, le dépôt ou un document public. Les clés publiques Supabase ne remplacent jamais les politiques RLS.
4. Toute donnée personnelle ou pédagogique doit être protégée par des politiques d’accès minimales, vérifiées avec des comptes de rôles différents.
5. Ne pas modifier simultanément plusieurs parcours critiques. Faire une sauvegarde/export avant les migrations et tester chaque migration sur une copie ou un environnement de test quand disponible.
6. Conserver l’identité ARSNH : vert profond `#173b32`, vert secondaire `#28634d`, or `#d8a94e`, logo officiel `logo_EwMO.svg`, interface française.
7. Ne jamais présenter les niveaux pédagogiques internes Master/Doctorat comme des diplômes d’État, grades universitaires, accréditations ou équivalences officielles.
8. Chaque fonction doit avoir un état explicite : prototype, en test, opérationnelle ou suspendue. Pas de promesse de fonctionnement sans test.

## 2. État initial observé dans le dépôt

Les fichiers suivants ont été retrouvés sur la branche principale au moment de l’audit initial :

- `index.html` : accueil institutionnel et navigation.
- `formations.html` : catalogue et contenus pédagogiques.
- `espace-pedagogique.html` : connexion Supabase, création de compte apprenant et parcours pédagogique.
- `academie-arsnh.html` : interface académique complémentaire.
- `recherche-scientifique.html` : recherche documentaire scientifique.
- `skills.html` : présentation des 12 Skills.
- `data-hub.html` : répertoire et outils de découverte de données.
- `laboratoire-donnees.html` : laboratoire de traitement et d’analyse.
- `plateforme-attestations.html` : gestion administrative des attestations.
- `verifier-attestation.html` : vérification publique par référence.
- `README.md` : documentation qui décrit encore un ancien prototype statique et doit être actualisée après audit complet.

Cet inventaire est un constat de présence de fichiers, pas une certification de fonctionnement. Les dépendances, tables Supabase, règles RLS, fonctions SQL, liens de navigation et parcours doivent être testés avant de qualifier chaque module d’opérationnel.

## 3. Architecture fonctionnelle cible

### A. Académie et espace apprenant
- Inscription, authentification, récupération de compte et profil.
- Catalogue des parcours, modules et ressources.
- Demandes d’inscription et validation selon les rôles.
- Tableau de bord : progression, modules terminés, évaluations disponibles, résultats, tentatives et historique.
- Règles d’éligibilité aux attestations pédagogiques calculées à partir des exigences propres à chaque parcours.
- Accessibilité mobile, messages d’erreur compréhensibles et états de chargement.

### B. Espace formateur et encadrement
- Profil et périmètre d’intervention du formateur.
- Affectation des apprenants et des groupes.
- Suivi pédagogique, commentaires et retours sur travaux.
- Dépôt de documents, protocoles et productions.
- Calendrier de suivi et historique des interventions.
- Permissions limitées aux apprenants et contenus attribués.

### C. Espace chercheur
- Fiches projets : titre, problématique, objectifs, méthode, zone d’étude, calendrier et statut.
- Gestion des versions de protocoles et documents.
- Journal de décisions méthodologiques.
- Bibliographie associée et export des références.
- Dictionnaire des variables, plan d’analyse et traçabilité des jeux de données.
- Espace de collaboration privé, sans publication automatique.

### D. Recherche et bibliothèque scientifique
- Recherche multi-source avec indication claire de la source originale.
- Métadonnées : titre, auteurs, année, DOI/PMID/PMCID lorsqu’ils existent, revue et lien.
- Détection des doublons et filtres documentaires.
- Bibliothèque personnelle et dossiers thématiques.
- Export RIS, BibTeX et CSV lorsque les métadonnées le permettent.
- Aucune référence, DOI ou citation ne doit être inventé.

### E. Data Hub et observatoire africain
- Répertoire panafricain organisé par pays, institution, domaine, indicateur et type de ressource.
- Codes pays ISO distincts et cohérents (par exemple NER, BFA, NGA).
- Sources officielles et partenaires : organisme, couverture géographique, période, fréquence, licence, date de vérification et URL.
- Profils pays et tableaux d’indicateurs avec définition, unité, année et source.
- Filtres par nutrition, santé, alimentation, agriculture, sécurité alimentaire et population.
- Signalement explicite des données manquantes, anciennes, estimées ou non vérifiées.
- Ne pas confondre répertoire de liens et connexion automatisée à une API.

### F. Laboratoire de données
- Import CSV/XLSX et aperçu avant traitement.
- Détection des types, valeurs manquantes, doublons, valeurs aberrantes et incohérences.
- Journal des transformations et possibilité de revenir à l’import initial.
- Dictionnaire de variables et règles de validation.
- Statistiques descriptives, tableaux croisés, tests et modèles uniquement lorsque les hypothèses sont vérifiées.
- Affichage des effectifs, dénominateurs, données manquantes, hypothèses, tailles d’effet et intervalles de confiance lorsque pertinents.
- Export des tableaux et graphiques, avec méthode et date d’analyse.
- Avertissements méthodologiques ; le laboratoire ne doit pas se présenter comme un remplacement universel de SPSS, R ou Stata.

### G. Collecte numérique et qualité
- Constructeur de formulaires avec types de questions et contraintes.
- Dictionnaire des variables, modalités, unités et règles de saut.
- Prévisualisation et test du questionnaire avant publication.
- Import/export documenté.
- Contrôles de cohérence et rapport d’anomalies.
- Gestion des versions du formulaire et du dictionnaire.
- Toute collecte de données personnelles exige une finalité, une base légitime, une information des participants, une durée de conservation et des mesures de sécurité adaptées.

### H. Communauté et événements
- Espaces thématiques modérés.
- Annonces, séminaires, webinaires et calendrier.
- Inscription aux événements et attestations de participation après validation réelle.
- Règles de conduite, signalement et modération.
- Pas de messagerie privée ni de publication publique sans contrôle des autorisations.

### I. Observatoire des opportunités
- Offres de stage, emploi, bourses, formations et appels à candidatures.
- Fiche complète : organisme, pays, échéance, conditions, lien officiel, date de vérification.
- Filtres par domaine, niveau, pays et type.
- Statut : ouvert, clôturé, à vérifier.
- Ne pas republier une opportunité expirée comme active.

### J. Administration, sécurité et gouvernance
- Gestion des rôles et permissions selon le principe du moindre privilège.
- Journal d’audit : acteur, action, objet, date et résultat, sans enregistrer les mots de passe ni les secrets.
- Contrôle des inscriptions, publications, évaluations et attestations.
- Gestion des incidents, sauvegardes et procédures de restauration.
- Vérification des politiques RLS sur chaque table exposée.
- Contrôle des fonctions RPC, validations côté serveur et limitation des abus.
- Politique de confidentialité, mentions institutionnelles et règles de conservation.

## 4. Modèle de rôles cible

Les rôles fonctionnels à examiner et à harmoniser avec le système d’autorisations déjà en place :

- **Administrateur général** : gouvernance globale et attribution des rôles.
- **Responsable pédagogique** : catalogue, parcours, inscriptions et validations pédagogiques.
- **Formateur** : contenus et apprenants qui lui sont affectés.
- **Chercheur** : ses projets, protocoles et données autorisées.
- **Apprenant** : son profil, ses inscriptions, ses contenus et ses résultats.
- **Gestionnaire des attestations** : demandes et dossiers autorisés.
- **Modérateur** : espaces communautaires et événements.
- **Visiteur** : pages publiques, répertoire public et vérification des attestations.

Ces rôles sont une cible fonctionnelle. Ils ne doivent pas être créés en base avant comparaison avec les rôles et tables déjà existants.

## 5. Ordre de réalisation

### Phase 0 — Audit et sécurisation
- Inventaire complet des pages, scripts, ressources, tables, fonctions RPC, politiques RLS et secrets.
- Cartographie des parcours et dépendances.
- Vérification des liens, erreurs console et affichage mobile.
- Sauvegarde des fichiers et export du schéma/base avant migration.
- Matrice des rôles et des permissions.

**Critère de sortie :** aucun développement structurel avant d’avoir identifié les composants critiques et les dépendances.

### Phase 1 — Socle utilisateur
- Authentification et récupération de compte.
- Profils et rôles cohérents.
- Tableau de bord apprenant.
- Progression et historique.
- Gestion formateur et permissions.

**Critère de sortie :** tests réussis avec un compte apprenant, un formateur et un administrateur.

### Phase 2 — Recherche et espace chercheur
- Projets, protocoles, versions et bibliographie.
- Bibliothèque et exports.
- Encadrement et commentaires.

**Critère de sortie :** un projet peut être créé, partagé selon permissions, suivi et archivé sans fuite de données.

### Phase 3 — Données et observatoire
- Répertoire panafricain structuré.
- Profils pays et indicateurs sourcés.
- Import, contrôle qualité et dictionnaire des données.
- Outils d’analyse et exports traçables.

**Critère de sortie :** chaque indicateur affiché possède une définition, une unité, une période et une source vérifiable.

### Phase 4 — Communauté et opportunités
- Événements et webinaires.
- Communauté modérée.
- Opportunités avec échéances et liens officiels.

**Critère de sortie :** modération, dates et états de publication testés.

### Phase 5 — Consolidation
- Tests de sécurité et d’autorisations.
- Accessibilité, performance et compatibilité mobile.
- Documentation utilisateur et administrateur.
- Plan de sauvegarde/restauration.
- Mise à jour du README et journal des versions.

## 6. Protocole de livraison de chaque évolution

Chaque livraison doit comprendre :

1. Le besoin et le parcours utilisateur visé.
2. Les fichiers et tables concernés.
3. Les risques de régression.
4. Les sauvegardes et migrations nécessaires.
5. Le code complet des fichiers modifiés lorsqu’un remplacement est demandé.
6. Les tests effectués et leurs résultats.
7. Les limites connues et les éléments qui restent à vérifier.
8. Le commit et la liste exacte des changements.

## 7. Indicateurs de qualité

- Aucun accès à des données d’un autre apprenant.
- Aucun droit administrateur accordé par simple modification du navigateur.
- Aucune clé secrète côté client.
- Aucune attestation émise sans critères de validation et trace d’approbation.
- Aucune donnée statistique affichée sans dénominateur et source/méthode.
- Aucune opportunité présentée comme ouverte sans échéance ou vérification.
- Aucun changement de navigation qui rende une page existante inaccessible.
- Tests sur ordinateur et mobile avant mise en production.

## 8. Prochaine action technique

Terminer l’audit du dépôt et du schéma Supabase existant. La première modification fonctionnelle sera choisie à partir des résultats de cet audit, en privilégiant le socle commun : rôles, permissions, profils, tableau de bord et journal d’audit. Aucune migration de base ne doit être exécutée sur la seule base de ce document.
