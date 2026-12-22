# ARSNH — Audit technique approfondi (dépôt GitHub)

**Date :** 22 décembre 2026  
**Dépôt :** `moussboukarysabiou-max/arsnh`  
**Branche inspectée :** `main`  
**Nature :** audit statique du dépôt et des scripts SQL. Cet audit ne constitue pas une inspection en direct du projet Supabase.

## 1. Résumé exécutif

Le dépôt comprend déjà un socle pédagogique et de sécurité substantiel. Il ne faut donc pas reconstruire les comptes, les inscriptions, les évaluations et les attestations sans raison. La priorité est de confirmer l’état réel de la base Supabase et de tester les droits avec des comptes distincts.

### Éléments repérés dans le dépôt

- Espace pédagogique : `espace-pedagogique.html`.
- Catalogue et contenus : `formations.html`, `academie-arsnh.html`.
- Recherche scientifique : `recherche-scientifique.html`.
- Skills : `skills.html`.
- Data Hub et répertoire panafricain : `data-hub.html`, `repertoire-panafricain.html`, `repertoire-afrique.json`.
- Laboratoire statistique : `laboratoire-donnees.html`.
- Portail administratif et vérification des attestations : `plateforme-attestations.html`, `verifier-attestation.html`.
- Migrations Supabase : rôles et sécurité pédagogique, évaluations, notation, certificats, gestion administrative des examens, catalogue et jeux d’évaluations.
- Tests et automatisation : scripts de validation statistique, tests navigateur et workflows GitHub Actions.
- Documentation existante : plan de validation externe, protocole de validation, références méthodologiques et rapport de validation statistique.

## 2. Architecture Supabase visible dans les migrations

### 2.1 Tables pédagogiques

La migration `20261222_arsnh_learning_security.sql` définit notamment :

- `arsnh_access_roles` : rôle actif, utilisateur et département.
- `arsnh_courses` : catalogue des formations.
- `arsnh_course_modules` : modules rattachés aux formations.
- `arsnh_enrollments` : demandes et statuts d’inscription.
- `arsnh_learning_events` : événements de progression.
- `arsnh_module_validations` : validations pédagogiques.
- `arsnh_assessment_attempts` : tentatives et notes.
- `arsnh_audit_logs` : journal des actions.

Les rôles explicitement présents dans cette migration sont `admin`, `department_manager`, `instructor` et `learner`.

### 2.2 Évaluations et protection des réponses

La migration `20261222_arsnh_assessments_and_grading.sql` définit les tables d’évaluations, questions, options et clés de réponses. Le script retire les privilèges directs sur la table des clés de réponses et utilise une fonction de soumission côté base.

Les fonctions repérées comprennent :

- `arsnh_submit_assessment` : soumission et correction d’une évaluation.
- `arsnh_get_course_progress` : calcul de progression.
- `arsnh_admin_save_assessment` et `arsnh_admin_publish_assessment` : gestion administrative des évaluations.

Le contrôle statique ne prouve pas que ces fonctions sont installées ni que les résultats sont corrects en production. Il faut les tester avec des comptes réels et des cas limites.

### 2.3 Sécurité et journalisation

La migration `20261222_arsnh_security_hardening_v1.sql` :

- réduit les privilèges directs sur certaines tables sensibles ;
- empêche la modification directe des tentatives et validations depuis le client ;
- ajoute des garde-fous sur l’identité d’une inscription et son rattachement ;
- ajoute des triggers d’audit sur plusieurs tables ;
- limite l’écriture du journal d’audit au mécanisme côté base.

Les fonctions de vérification des rôles utilisent `SECURITY DEFINER`, un `search_path` fixé et, pour les fonctions pédagogiques concernées, `row_security = off`. Ce type de fonction mérite toujours un contrôle minutieux des droits d’exécution, de son propriétaire et des objets qu’elle peut atteindre.

### 2.4 Attestations pédagogiques

La migration `20261222_arsnh_certificates.sql` définit `arsnh_certificates`, un stockage privé `arsnh-certificates` limité aux PDF de 10 Mo et des politiques de lecture/téléversement. Un garde-fou contrôle l’éligibilité avant émission.

À distinguer du portail administratif historique qui gère les demandes et dossiers d’attestation. Les deux circuits doivent conserver des règles, statuts, références et écrans clairement séparés.

## 3. Contrôles prioritaires avant toute nouvelle migration

Les contrôles suivants sont indispensables et ne peuvent pas être conclus à partir des seuls fichiers GitHub :

1. Vérifier dans Supabase quelles migrations ont effectivement été exécutées.
2. Comparer les tables, colonnes, contraintes, index, triggers et fonctions SQL réels avec les scripts du dépôt.
3. Contrôler l’état RLS de toutes les tables exposées au client.
4. Lister les politiques RLS existantes, y compris les politiques historiques qui pourraient rester actives en parallèle.
5. Vérifier les privilèges effectifs `anon`, `authenticated` et `service_role`.
6. Confirmer que le rôle administrateur actif est bien dans `arsnh_access_roles`, source d’autorité définie par les migrations.
7. Vérifier que les rôles hérités dans `profiles` ne peuvent pas accorder de privilèges indépendamment.
8. Vérifier le stockage privé, les chemins de fichiers, les politiques de lecture et les URL signées.
9. Tester la soumission d’évaluation, les limites de tentatives, la durée, le seuil de réussite, l’idempotence et la confidentialité des clés de correction.
10. Tester l’émission et la révocation des attestations, ainsi que la vérification publique par référence.

## 4. Matrice minimale de tests d’autorisation

| Scénario | Apprenant A | Apprenant B | Formateur | Responsable de département | Administrateur |
|---|---|---|---|---|---|
| Lire son profil | Autorisé | Autorisé | Autorisé | Autorisé | Autorisé |
| Lire le profil d’un autre apprenant | Refusé | Refusé | Selon affectation | Selon périmètre | Selon nécessité administrative |
| Lire ses propres résultats | Autorisé | Autorisé | Selon affectation | Selon périmètre | Autorisé |
| Modifier une note directement depuis le navigateur | Refusé | Refusé | Refusé | Refusé | Refusé ; utiliser le flux autorisé |
| Soumettre une évaluation publiée | Selon inscription active | Selon inscription active | Refusé comme apprenant, sauf compte séparé | Refusé comme apprenant, sauf compte séparé | Refusé comme apprenant, sauf compte séparé |
| Attribuer un rôle administrateur | Refusé | Refusé | Refusé | Refusé | Seul mécanisme d’administration contrôlé |
| Lire les clés de réponses | Refusé | Refusé | Refusé | Refusé | Pas de lecture client directe |
| Lire un PDF de certificat d’un autre apprenant | Refusé | Refusé | Refusé sauf droit explicite | Selon autorisation explicite | Autorisé selon politique |
| Écrire une entrée d’audit depuis le navigateur | Refusé | Refusé | Refusé | Refusé | Refusé ; journal alimenté côté base |

Cette matrice est une cible de test. Elle ne signifie pas que les résultats ont déjà été observés.

## 5. Points de vigilance

- **Migrations datées le même jour :** vérifier l’ordre d’application exact et l’état réel du schéma. Ne pas réexécuter un script au hasard.
- **Rôles historiques et rôles actifs :** la migration de compatibilité indique que `arsnh_access_roles` est la source d’autorité ; tester tous les écrans qui lisent encore `profiles.role`.
- **Évaluations :** s’assurer que les clés de réponses ne sont jamais renvoyées dans les requêtes de lecture utilisées par l’interface.
- **Formateur :** vérifier précisément son périmètre de lecture et de correction ; ne pas supposer qu’un rôle défini possède déjà tous les écrans et permissions attendus.
- **Deux systèmes d’attestations :** éviter la confusion entre certificat pédagogique lié à une inscription et attestation administrative.
- **Données personnelles :** ne pas utiliser de vraies données d’apprenants pour les tests de démonstration.
- **Documentation :** le README doit être réécrit après l’inventaire complet ; il ne doit pas annoncer comme terminées les fonctions qui restent à valider.

## 6. Tests et automatisation déjà présents

Le dépôt contient notamment :

- `tests/validation-statistique.cjs`
- `tests/navigateur-laboratoire.cjs`
- `tests/references-statistiques.R`
- `tests/PROTOCOLE-VALIDATION-v1.md`
- `tests/PLAN-AUDIT-VALIDATION-EXTERNE-v1.md`
- workflows `.github/workflows/tests-navigateur.yml` et `.github/workflows/validation-statistique.yml`.

Leur présence ne signifie pas qu’ils passent au dernier commit. Il faut consulter les exécutions GitHub Actions et leurs journaux avant de déclarer la validation réussie.

## 7. Décision de développement

**Aucune nouvelle migration Supabase n’est proposée dans cet audit.** Le socle d’autorisations, de progression, d’évaluations et d’audit existe déjà sous forme de scripts. Le prochain travail doit être un contrôle en lecture seule du schéma actif et un test d’autorisation sur des comptes de rôles distincts.

Après confirmation, le premier développement recommandé est un tableau de bord unifié qui réutilise les données et fonctions existantes, sans dupliquer les tables ni réinventer les statuts.
