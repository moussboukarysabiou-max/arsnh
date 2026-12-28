# ARSNH RESEARCH NETWORK — Politique de gouvernance des données v1.0

**Statut :** cadre de conception à valider avant ouverture du service  
**Date :** 28 décembre 2026  
**Langue :** français  
**Périmètre :** données des comptes, profils scientifiques, collaborations, groupes, opportunités et modération.

> Ce document constitue un cadre de conception. Il ne remplace pas une politique de confidentialité juridiquement validée ni les obligations applicables dans les pays où le service sera utilisé.

## 1. Objectifs

La gouvernance des données vise à garantir que les informations traitées par ARSNH Research Network sont :
- collectées pour des finalités précises et légitimes ;
- limitées à ce qui est nécessaire ;
- exactes et actualisables ;
- protégées contre les accès et divulgations non autorisés ;
- conservées pendant une durée définie ;
- supprimées ou anonymisées lorsque leur conservation n'est plus justifiée.

## 2. Catégories et finalités

| Catégorie | Exemples | Finalité | Visibilité par défaut |
|---|---|---|---|
| Compte | identifiant Auth, email | connexion et sécurité | Privée |
| Profil | nom d'affichage, pays, région | identification scientifique | Privée jusqu'au consentement |
| Expertise | domaines, méthodes, langues | recherche de compétences | Privée jusqu'au consentement |
| Affiliation | institution, fonction déclarée | contexte professionnel | Privée jusqu'au consentement |
| Liens publics | ORCID, page institutionnelle, dépôt | référencement volontaire | Publique uniquement si sélectionnée |
| Collaboration | demandes, messages structurés, statut | mise en relation | Participants uniquement |
| Groupe | appartenance, rôle, invitations | travail collectif | Membres autorisés |
| Opportunité | appel, échéance, organisme | diffusion d'opportunités | Publique après modération |
| Modération | signalement, décision, motif | prévention et traitement des abus | Accès restreint |
| Audit | action sensible, acteur, date | sécurité et traçabilité | Accès restreint |

Les données de santé, opinions politiques, religion, origine ethnique, informations biométriques, pièces d'identité et données personnelles sans rapport avec la collaboration scientifique ne doivent pas être collectées dans la version initiale.

## 3. Consentement et visibilité

Le service doit distinguer :
1. le consentement à créer un compte ;
2. le consentement à rendre un profil consultable publiquement ;
3. le choix de rendre visibles des champs spécifiques ;
4. l'accord pour recevoir des sollicitations de collaboration ;
5. l'accord pour figurer dans une équipe ou un projet public.

Aucune case ne doit être précochée. Les consentements doivent être horodatés et associés à la version du texte accepté. Le retrait de la publication doit rendre le profil non public sans supprimer automatiquement les éléments nécessaires à la sécurité ou aux obligations légitimes de conservation.

## 4. Exactitude et statut des informations

Chaque information professionnelle doit être distinguée selon son origine :
- **Déclarée par le membre** : information fournie par le titulaire, non vérifiée par ARSNH.
- **Lien externe fourni** : lien public choisi par le membre, sans validation automatique de son contenu.
- **Vérifiée** : information contrôlée selon une procédure interne documentée, avec date, méthode et responsable du contrôle.
- **Non vérifiée / contrôle expiré** : contrôle absent, incomplet ou devenu ancien.

Le terme « vérifié » ne doit jamais être attribué sur la seule base d'une adresse email, d'un logo, d'un lien web ou d'une déclaration.

## 5. Durées de conservation — politique à fixer

Aucune durée arbitraire ne doit être codée avant validation juridique et opérationnelle. Un registre de conservation doit préciser, pour chaque catégorie :
- la finalité ;
- le point de départ de la durée ;
- la durée retenue et sa justification ;
- le responsable ;
- le sort final : suppression, anonymisation ou archivage restreint ;
- les exceptions éventuelles en cas de litige ou d'obligation légale.

Les comptes inactifs, demandes clôturées, signalements, journaux d'audit et justificatifs doivent avoir des règles distinctes. Les documents justificatifs ne doivent pas être conservés « au cas où ».

## 6. Droits et demandes des personnes

Prévoir un parcours accessible permettant, sous réserve du droit applicable :
- d'accéder aux données du compte ;
- de corriger les informations ;
- de modifier les préférences de visibilité ;
- de retirer le consentement à la publication ;
- de demander une copie dans un format exploitable ;
- de demander la suppression du compte ;
- de signaler une erreur, une usurpation ou une publication non autorisée.

Les demandes doivent être suivies avec un identifiant, une date de réception, un statut et une date de clôture. Une vérification proportionnée de l'identité du demandeur est nécessaire avant toute divulgation ou suppression sensible.

## 7. Sécurité et responsabilités

- Supabase Auth gère l'identité ; les rôles applicatifs sont attribués et contrôlés côté serveur.
- Les tables exposées sont protégées par RLS et testées avec plusieurs comptes.
- Les coordonnées et documents justificatifs sont séparés des champs publics.
- Les buckets contenant des documents personnels sont privés.
- Les secrets ne sont jamais stockés dans le dépôt public ni dans le JavaScript livré au navigateur.
- Les accès administratifs sont limités, protégés et journalisés.
- Les sauvegardes, restaurations et procédures d'incident sont documentées et testées.
- Les prestataires et sous-traitants éventuels doivent être identifiés et évalués avant l'ouverture.

## 8. Incidents et violations de données

Un processus interne doit prévoir :
1. réception et enregistrement du signalement ;
2. limitation immédiate de l'exposition ;
3. conservation des éléments techniques utiles ;
4. évaluation de la nature et de l'ampleur de l'incident ;
5. décision sur les notifications requises selon les textes applicables ;
6. correction, retour d'expérience et mesures préventives.

Ne pas promettre une notification dans un délai légal précis avant d'avoir déterminé les juridictions et obligations applicables.

## 9. Gouvernance institutionnelle

Avant mise en production, ARSNH doit désigner explicitement :
- le responsable institutionnel du traitement ;
- le responsable opérationnel de la plateforme ;
- les personnes autorisées à modérer ;
- le responsable des demandes relatives aux données ;
- les personnes habilitées à administrer Supabase ;
- la procédure de revue périodique des droits.

Le rôle de fondateur ou d'administrateur technique ne donne pas automatiquement un droit illimité de consultation de toutes les données privées.

## 10. Conditions préalables à l'ouverture

- [ ] Pays de déploiement et cadre juridique examinés.
- [ ] Responsable du traitement et contacts identifiés.
- [ ] Politique de confidentialité publiée et versionnée.
- [ ] Registre des données et durées de conservation approuvé.
- [ ] Consentement distinct pour l'annuaire public.
- [ ] Parcours de retrait et suppression testé.
- [ ] Sous-traitants et transferts de données évalués.
- [ ] RLS et stockage privé testés.
- [ ] Procédure de gestion des incidents documentée.
- [ ] Revue de sécurité et validation institutionnelle effectuées.

## 11. Décision

Tant que les éléments ci-dessus ne sont pas approuvés, le Research Network reste en phase de conception et de tests internes. Aucune collecte publique de profils nominatifs ne doit commencer.
