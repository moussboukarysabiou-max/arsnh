# ARSNH RESEARCH NETWORK — Spécification fonctionnelle v1.0

**Statut :** spécification de conception  
**Version :** 1.0  
**Date :** 28 décembre 2026  
**Dépôt :** `moussboukarysabiou-max/arsnh`  
**Périmètre :** réseau de collaboration scientifique en nutrition humaine et disciplines connexes.

## 1. Finalité

ARSNH RESEARCH NETWORK doit faciliter la découverte de compétences, la constitution d'équipes et la mise en relation scientifique entre chercheurs, enseignants, étudiants, institutions et professionnels en Afrique et à l'international.

Le réseau est un outil de collaboration. Il ne constitue ni un ordre professionnel, ni un registre d'accréditation, ni une validation institutionnelle des titres déclarés.

## 2. Principes non négociables

1. **Consentement explicite :** aucun profil personnel n'est publié sans validation de son titulaire.
2. **Minimisation des données :** ne collecter que les informations utiles à la collaboration.
3. **Confidentialité par défaut :** courriel, téléphone, adresse, pièces justificatives et échanges privés ne sont jamais publics par défaut.
4. **Vérification distincte de la déclaration :** un profil déclaré n'est pas un profil vérifié. Les badges de vérification exigent un contrôle documenté.
5. **Pas de faux comptes ni de faux indicateurs :** aucun nombre de membres, publication ou institution ne doit être simulé.
6. **Modération et signalement :** mécanisme de signalement, suspension et traitement des abus.
7. **Accessibilité et sobriété :** interface française en priorité, mobile-first, légère et utilisable avec une connexion limitée.
8. **Séparation des projets :** ce chantier concerne exclusivement le dépôt ARSNH et ne doit modifier aucun projet distinct.

## 3. Publics et rôles

- **Visiteur :** consulte uniquement les informations explicitement publiques.
- **Membre :** gère son propre profil, ses intérêts et ses demandes.
- **Responsable de groupe :** anime un groupe ou une équipe et gère ses invitations.
- **Modérateur :** traite les signalements et contenus selon une procédure tracée.
- **Administrateur :** gère les paramètres et les rôles côté serveur, avec journalisation.

Les rôles ne doivent jamais être attribués par une variable JavaScript, un champ modifiable côté client ou une simple adresse électronique. Les autorisations doivent être vérifiées côté serveur.

## 4. Profil scientifique minimal

Champs proposés, tous facultatifs sauf ceux strictement nécessaires au compte :

- nom d'affichage ;
- pays et ville ou région (pas d'adresse personnelle) ;
- affiliation déclarée ;
- fonction ou statut déclaré ;
- domaines d'expertise ;
- méthodes et logiciels maîtrisés ;
- thèmes de recherche ;
- langues de travail ;
- résumé professionnel ;
- liens publics choisis par le membre (ORCID, page institutionnelle, publications) ;
- disponibilité à collaborer ;
- visibilité du profil et préférences de contact.

Ne pas collecter de données sensibles sans nécessité et base légitime. Ne jamais publier de documents d'identité, diplômes ou coordonnées privées.

## 5. Fonctions du produit

### Phase A — Répertoire public contrôlé
- recherche par pays, domaine, méthode, langue et affiliation ;
- filtres accessibles et pagination ;
- profils publics uniquement sur consentement ;
- indication claire « déclaré par le membre » ;
- date de dernière mise à jour du profil ;
- aucun classement automatique de la valeur des chercheurs.

### Phase B — Collaboration
- propositions de collaboration structurées ;
- demandes privées acceptées ou refusées par le destinataire ;
- groupes et équipes de recherche ;
- invitations révocables ;
- espaces de projet avec rôles limités ;
- historique des décisions et des changements d'accès.

### Phase C — Valorisation
- liens vers publications et dépôts ouverts ;
- appels à collaboration et séminaires ;
- opportunités de mentorat ;
- export de profil contrôlé par le membre ;
- statistiques agrégées uniquement si elles ne permettent pas de réidentifier les membres.

## 6. Modèle de données Supabase envisagé

Les noms définitifs doivent être comparés au schéma réel avant toute migration.

- `researcher_profiles` : profil et paramètres de visibilité.
- `researcher_expertise` : domaines et compétences normalisés.
- `researcher_links` : liens publics fournis par le membre.
- `collaboration_requests` : demandes privées et statuts.
- `research_groups` : groupes et équipes.
- `research_group_members` : adhésions et rôles dans un groupe.
- `research_opportunities` : appels à collaboration.
- `network_reports` : signalements et suivi de modération.
- `network_audit_log` : journal des opérations sensibles.

Prévoir clés étrangères, contraintes, index de recherche, horodatages, règles de conservation et suppression de compte.

## 7. Sécurité Supabase et RLS

Les règles suivantes sont obligatoires avant toute ouverture :

- un membre peut lire et modifier son propre profil ;
- les visiteurs ne peuvent lire que les profils dont la visibilité est publique et le consentement actif ;
- les demandes de collaboration ne sont visibles que par leurs participants et les rôles autorisés ;
- les membres d'un groupe ne voient que les espaces auxquels ils appartiennent ;
- seuls les responsables autorisés peuvent gérer les adhésions de leur groupe ;
- les opérations de modération sont limitées aux modérateurs et administrateurs ;
- aucune clé `service_role` dans le navigateur ou dans le dépôt ;
- les politiques RLS sont testées avec des comptes de rôles différents ;
- les suppressions et changements de rôle sont journalisés.

Ne pas exécuter de migration avant inspection du schéma Supabase réel et sauvegarde appropriée.

## 8. Parcours utilisateur

1. Le visiteur découvre la mission, les règles et la politique de confidentialité.
2. Le candidat crée un compte ou se connecte.
3. Il complète un profil minimal et choisit séparément les champs publics.
4. Il prévisualise son profil public avant publication.
5. Il confirme explicitement la publication.
6. Il reçoit des demandes de collaboration sans exposer ses coordonnées privées.
7. Il peut refuser, bloquer, signaler ou retirer son profil à tout moment.
8. La suppression du compte déclenche une procédure documentée de suppression ou d'anonymisation selon les obligations applicables.

## 9. Critères d'acceptation

### Fonctionnels
- aucune fiche privée accessible par URL directe ;
- consentement requis avant toute publication ;
- filtres combinables et pagination corrects ;
- demandes acceptées, refusées et révoquées avec états cohérents ;
- prévisualisation identique au rendu public ;
- export limité aux données autorisées.

### Sécurité
- tests RLS positifs et négatifs pour chaque rôle ;
- absence de secrets dans les fichiers publics et bundles ;
- contrôle d'accès côté serveur à chaque opération sensible ;
- protection contre les accès directs aux identifiants d'autres membres ;
- limitation de débit et protections anti-spam ;
- procédure de signalement et journal d'audit.

### Qualité
- tests unitaires des règles métier ;
- tests d'intégration Supabase ;
- tests navigateur mobile et bureau ;
- vérification clavier, libellés et contrastes ;
- tests de régression du portail, des formations et des attestations ;
- déploiement seulement après succès des contrôles requis.

## 10. Plan de réalisation

1. Auditer le schéma Supabase et les politiques RLS existantes sans les modifier.
2. Concevoir le modèle de données et les migrations réversibles.
3. Implémenter l'authentification et le profil privé.
4. Ajouter le consentement et la prévisualisation publique.
5. Construire le répertoire public et ses filtres.
6. Ajouter demandes, groupes et invitations.
7. Mettre en place modération, audit, limitation de débit et suppression.
8. Exécuter les tests de sécurité, fonctionnels et de régression.
9. Publier progressivement, avec possibilité de désactivation immédiate.

## 11. Hors périmètre de la v1

- validation automatique de diplômes ou titres ;
- classement ou notation des chercheurs ;
- messagerie privée temps réel ;
- collecte massive de profils depuis des sources tierces ;
- publication automatique de coordonnées ;
- promesse de vérification institutionnelle sans procédure probante.

## 12. Décision de lancement

La première livraison publique doit rester une page de présentation et d'information tant que l'authentification, le consentement, les politiques RLS et la modération ne sont pas testés. Aucun annuaire nominatif ne doit être ouvert sur la seule base de données de démonstration.
