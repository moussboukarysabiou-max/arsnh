# ARSNH — Schéma directeur intégré et plan de finalisation de la plateforme

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** document directeur. Il organise les travaux et fixe les critères de livraison ; il ne certifie pas que tous les modules sont déjà opérationnels.

## 1. Vision institutionnelle

L'ARSNH est une académie indépendante de recherche en nutrition humaine à vocation africaine. Sa plateforme doit soutenir la formation, la recherche, la veille scientifique, l'analyse de données et la collaboration.

Devise : « La rigueur scientifique au service de la nutrition et de la santé des populations. »

Les parcours et niveaux pédagogiques internes (Master/Doctorat) sont des niveaux de formation propres à l'ARSNH. Ils ne doivent jamais être présentés comme des diplômes d'État, grades universitaires reconnus, accréditations ou équivalences officielles.

## 2. Architecture fonctionnelle cible

### Pôle 1 — Institution et information
- Accueil et présentation.
- Gouvernance, mission, charte et contacts validés.
- Présentation des départements et équipes.
- Actualités et annonces institutionnelles.

### Pôle 2 — Formation et pédagogie
- Catalogue des domaines et modules.
- Référentiel pédagogique et ressources.
- Comptes apprenants et inscriptions.
- Évaluations, notes, suivi de progression.
- Gestion des formateurs et responsables pédagogiques.
- Attestations internes selon les règles publiées.

### Pôle 3 — Recherche scientifique
- Espace chercheur.
- Protocoles et plans d'analyse.
- Dictionnaires de variables et documentation.
- Bibliographie et gestion des références.
- Projets et productions scientifiques.
- Centre de veille scientifique.

### Pôle 4 — Données et méthodes
- Data Hub panafricain.
- Répertoire des sources et jeux de données.
- Observatoire africain de la nutrition.
- Laboratoire statistique.
- Outils de calcul et d'anthropométrie.
- Outils de diversité alimentaire.

### Pôle 5 — Communauté scientifique
- Profils membres.
- Groupes thématiques.
- Projets collaboratifs.
- Événements, publications et opportunités.
- Forum modéré et mentorat.

### Pôle 6 — Administration et qualité
- Authentification et rôles.
- Gestion des inscriptions et évaluations.
- Gestion des attestations et vérification.
- Journal d'audit.
- Gestion des contenus, sécurité, sauvegardes et conformité.

## 3. Parcours utilisateurs à garantir

### Visiteur
Accueil → présentation → formations/recherche/ressources → contact.

### Apprenant
Création de compte → connexion → demande d'inscription → validation → accès aux modules → évaluation → consultation des résultats → progression → demande/émission d'attestation si critères atteints.

### Formateur
Connexion → espace autorisé → ressources et évaluations assignées → suivi des apprenants autorisés → saisie ou proposition de résultats → validation selon délégation.

### Responsable pédagogique
Gestion des modules et évaluations → publication → suivi des inscriptions et résultats → contrôle des critères de progression → proposition de délivrance.

### Chercheur
Connexion → profil → projet → protocole → données documentées → plan d'analyse → analyses → rapport → partage autorisé.

### Administrateur
Gestion des comptes et rôles → contrôle des autorisations → audit → administration des contenus et paramètres. Les privilèges sont attribués côté serveur, jamais par simple modification du navigateur.

## 4. Source de vérité et intégration

- Supabase Auth : identité et authentification.
- Table de rôles faisant autorité : vérifier le schéma actif avant toute modification.
- Base de données : source de vérité pour inscriptions, évaluations, notes, validations et attestations.
- Stockage privé : fichiers confidentiels et attestations privées avec accès contrôlé.
- GitHub Pages : diffusion des pages statiques publiques.
- Dépôt GitHub : historique des versions et des changements.

Ne pas multiplier les comptes, tables de profil ou systèmes d'autorisation concurrents. Les règles critiques doivent être appliquées côté serveur et par RLS.

## 5. Principes de conception communs

- Identité visuelle cohérente : vert profond #173b32, vert secondaire #28634d, or #d8a94e.
- Navigation uniforme et liens internes vérifiés.
- Pages adaptées au mobile et au bureau.
- Accessibilité clavier, contraste et libellés explicites.
- Messages d'erreur compréhensibles.
- États de chargement, vide, succès et échec.
- Aucun bouton décoratif ou sans action.
- Aucune donnée, statistique, source ou référence inventée.
- Affichage de la date de mise à jour pour les contenus évolutifs.
- Respect des licences et confidentialité.

## 6. Ordre de finalisation recommandé

### Priorité critique — sécuriser les parcours existants
1. Vérifier connexion et récupération de compte.
2. Vérifier rôles réels et accès administrateur.
3. Vérifier création et validation des inscriptions.
4. Vérifier publication et visibilité des évaluations.
5. Vérifier calcul, sauvegarde et consultation des notes.
6. Vérifier progression et critères des attestations.
7. Vérifier contrôle d'accès et téléchargement des attestations.
8. Tester le parcours apprenant complet avec un compte non administrateur.

### Priorité haute — stabiliser la recherche et les données
9. Auditer les pages de recherche et les liens de navigation.
10. Vérifier les sources et fonctions réelles du Data Hub.
11. Valider les outils de calcul et le laboratoire.
12. Construire l'Observatoire à partir de jeux documentés.
13. Mettre en place les rapports et exports reproductibles.

### Priorité haute — communauté
14. Diagnostiquer les tables et politiques Supabase.
15. Déployer profils et visibilité.
16. Ajouter groupes et projets.
17. Ajouter événements, publications et opportunités.
18. Mettre en place modération et gouvernance.

### Priorité finale — qualité de livraison
19. Audit de tous les liens et pages 404.
20. Tests mobile, navigateur et accessibilité.
21. Vérification PWA et stratégie de mise à jour du service worker.
22. Vérification des secrets, politiques RLS, stockage et sauvegardes.
23. Documentation utilisateur et guide administrateur.
24. Publication d'un journal de versions et d'une procédure de support.

## 7. Tableau de suivi à tenir

Pour chaque fonction, enregistrer :
- nom du module ;
- page ou fichier concerné ;
- statut : à auditer, à corriger, en développement, testé, déployé ;
- preuve de test ;
- commit concerné ;
- responsable ;
- date de vérification ;
- défauts connus.

Ne jamais transformer « documenté » en « développé », « développé » en « testé », ni « testé » en « déployé » sans preuve correspondante.

## 8. Tests transversaux obligatoires

- Utilisateur anonyme, apprenant, formateur, responsable et administrateur.
- Accès direct aux URL et appels API.
- Tentatives de lecture/modification non autorisées.
- Perte de réseau et erreurs serveur.
- Doublons et soumissions répétées.
- Navigation mobile.
- Récupération de mot de passe et expiration de session.
- Export et intégrité des fichiers.
- Cohérence des données après rechargement.
- Restauration de sauvegarde.

## 9. Livrables de finalisation

1. Inventaire des pages et fonctionnalités réellement présentes.
2. Matrice rôles × permissions.
3. Diagnostic Supabase non destructif.
4. Rapport de tests des parcours apprenants.
5. Rapport de sécurité et RLS.
6. Registre des sources scientifiques et licences.
7. Documentation des méthodes statistiques.
8. Guide apprenant.
9. Guide formateur et responsable pédagogique.
10. Guide administrateur.
11. Politique de confidentialité et charte communautaire.
12. Journal de versions.

## 10. Conditions de lancement public

La plateforme ne doit être annoncée comme entièrement opérationnelle que lorsque :
- les parcours prioritaires sont testés de bout en bout ;
- les rôles et autorisations sont vérifiés ;
- les données et attestations sont correctement protégées ;
- les pages et liens critiques fonctionnent ;
- les contenus institutionnels et contacts sont validés ;
- les limites des niveaux pédagogiques internes sont clairement indiquées ;
- les procédures de support et de sauvegarde sont disponibles.

**Décision de pilotage :** stabiliser d'abord l'espace pédagogique, les comptes, les évaluations et les attestations, car ils touchent directement les apprenants. Déployer ensuite les modules de recherche, de données et de communauté par lots vérifiables. La priorité est une plateforme fiable et cohérente, pas une accumulation de fonctionnalités non testées.
