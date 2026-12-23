# ARSNH — Audit initial des parcours pédagogiques et des attestations

**Date :** 23 décembre 2026  
**Version :** 1.0  
**Périmètre :** inspection statique des fichiers GitHub `espace-pedagogique.html`, `formations.html`, `plateforme-attestations.html`, `verifier-attestation.html` et du script `supabase/diagnostic-lecture-seule.sql`.

## 1. Limite de l'audit

Cet audit porte sur le code source disponible dans le dépôt. Il ne constitue pas un test connecté à la base Supabase active, ni une validation de bout en bout dans un navigateur authentifié. Les tables, fonctions SQL, politiques RLS et données réelles doivent être vérifiées dans le projet Supabase.

## 2. Constatations vérifiées dans le code

### 2.1 Espace pédagogique
- Le fichier `espace-pedagogique.html` utilise Supabase Auth.
- Il lit le rôle actif dans `arsnh_access_roles`.
- Les rôles attendus dans l'interface incluent `admin`, `department_manager`, `instructor` et `learner`.
- Le catalogue utilise notamment `arsnh_courses`, les inscriptions `arsnh_enrollments`, les enseignements complémentaires `arsnh_teachings`.
- Le fichier prévoit des espaces distincts pour apprenant, administration, évaluations, notes et attestations.
- Le code affiche un avertissement indiquant que les permissions formateur ne sont pas encore activées dans les règles de sécurité Supabase.
- Le suivi de progression local de `formations.html` utilise `localStorage`. Il ne doit pas être confondu avec une progression officiellement validée en base.

### 2.2 Portail de gestion des attestations
Avant le commit `f0abdcd20f5c77032911b0fbda16d3f44f3b8ecf`, `plateforme-attestations.html` autorisait l'accès sur la base de `profiles.role`. L'espace pédagogique utilise déjà `arsnh_access_roles` comme source de vérité.

Le commit `f0abdcd20f5c77032911b0fbda16d3f44f3b8ecf` a aligné le contrôle d'accès de la page de gestion des attestations sur `arsnh_access_roles` :
- rôle actif lu pour l'utilisateur connecté ;
- accès limité aux rôles `admin` et `department_manager` ;
- responsable obligatoirement associé à un département ;
- `profiles` ne sert plus qu'à récupérer les éléments d'identité affichés.

Ce changement est enregistré dans GitHub. Il n'est pas encore déclaré validé en production : les politiques RLS sur les tables utilisées par le portail doivent être testées.

### 2.3 Vérification publique des attestations
Le fichier `verifier-attestation.html` appelle la fonction RPC `verify_arsnh_certificate`. La vérification dépend donc de l'existence, de la signature, des droits d'exécution et du résultat réel de cette fonction dans Supabase. Le code seul ne permet pas de confirmer qu'elle est installée ou correctement sécurisée.

### 2.4 Formations
Le fichier `formations.html` contient les 36 modules et des états de progression conservés dans le navigateur. Les données locales peuvent être utiles à l'expérience pédagogique, mais les décisions officielles d'inscription, d'évaluation, de validation et de délivrance d'attestation doivent provenir de la base centrale et des règles serveur.

## 3. Risques prioritaires

1. **Divergence de rôles :** éviter que `profiles.role` accorde des privilèges différents de `arsnh_access_roles`.
2. **RLS :** vérifier que chaque table sensible applique des règles serveur cohérentes avec les rôles réels.
3. **Périmètre départemental :** un responsable de département ne doit voir et traiter que les demandes de son département, y compris via appels directs.
4. **Approbation :** un bouton masqué dans l'interface ne constitue pas un contrôle d'autorisation. L'approbation et la révocation doivent être protégées côté base.
5. **Numérotation :** le numéro de certificat doit être attribué de manière atomique et unique côté serveur.
6. **PDF et stockage :** les attestations privées ne doivent pas être publiées dans un bucket public ni accessibles par URL permanente.
7. **Vérification publique :** la fonction RPC ne doit exposer que les champs strictement nécessaires à l'authentification d'un document.
8. **Progression :** le localStorage ne doit pas servir de preuve officielle d'accomplissement d'un module.
9. **Formateurs :** les droits formateur doivent rester limités jusqu'à validation de leurs politiques et parcours.
10. **Contacts institutionnels :** les coordonnées affichées doivent être confirmées avant toute harmonisation globale.

## 4. Contrôles à exécuter dans Supabase

Le dépôt contient `supabase/diagnostic-lecture-seule.sql`, un script de diagnostic non destructif. Il doit être exécuté dans le SQL Editor du projet actif. Examiner notamment :
- tables présentes et RLS activée ;
- politiques RLS ;
- fonctions et paramètres SECURITY DEFINER ;
- privilèges anon/authenticated/service_role ;
- triggers ;
- présence des tables et fonctions pédagogiques ;
- répartition des rôles sans exposer les identités.

Ne pas appliquer de migration ni remplacer de politique avant d'avoir obtenu les résultats de ce diagnostic et identifié les dépendances existantes.

## 5. Scénarios de test de bout en bout

### Apprenant
- créer un compte ;
- confirmer l'e-mail si requis ;
- se connecter ;
- consulter les formations publiées ;
- demander une inscription ;
- constater l'état en attente ;
- accéder après activation ;
- passer une évaluation publiée ;
- vérifier la persistance de la note après reconnexion ;
- consulter sa progression réelle ;
- consulter uniquement ses propres attestations.

### Administrateur
- se connecter avec un rôle `admin` actif ;
- consulter les demandes ;
- publier/retirer une évaluation ;
- consulter les résultats ;
- valider une demande d'attestation ;
- vérifier l'unicité de la référence ;
- générer le PDF ;
- révoquer une attestation ;
- vérifier que la page publique reflète l'état réel.

### Responsable de département
- accéder avec le rôle actif et un département associé ;
- voir uniquement les demandes de son département ;
- ne pas pouvoir approuver ou révoquer si ce droit ne lui est pas explicitement accordé ;
- tenter un accès direct à un autre département et être refusé côté serveur.

### Tests de sécurité
- utilisateur anonyme ;
- apprenant tentant un appel RPC administratif ;
- utilisateur désactivé ;
- rôle historique `profiles.role=admin` sans rôle actif dans `arsnh_access_roles` ;
- rôle actif retiré pendant une session ;
- référence d'attestation inexistante ou révoquée ;
- tentative d'accès à un fichier privé par URL directe.

## 6. Critères de clôture

Le parcours ne sera déclaré stable qu'après :
- diagnostic Supabase archivé ;
- politiques RLS examinées et testées ;
- test des quatre profils d'accès ;
- parcours apprenant complet réussi ;
- numérotation et PDF contrôlés ;
- vérification publique testée ;
- absence d'accès croisé entre départements ;
- preuve de persistance des notes et validations ;
- aucun bouton critique sans action effective.

## 7. Décision

Le premier correctif de cohérence des rôles du portail d'attestations est commité. La prochaine action nécessaire n'est pas une migration aveugle : c'est l'exécution du diagnostic en lecture seule dans le projet Supabase actif, puis la correction ciblée des règles et fonctions à partir des résultats observés.
