# NUTRISCAN TRUST — Spécification du registre de confiance et de révocation

**Version :** 0.1  
**Date :** 31 décembre 2026  
**Statut :** spécification de conception — aucun registre serveur n'est déployé par ce document.  
**Périmètre :** clés de signature, statuts de confiance, révocations, preuves minimales et checkpoints d'intégrité.

## 1. Décision d'architecture

Le registre TRUST doit être un service de confiance minimal, indépendant de l'outil local de signature et du moteur IFANT. Il ne doit ni calculer un score nutritionnel, ni héberger les microdonnées, ni transformer une signature valide en certification scientifique.

La première version cible un registre append-only logique, adossé à une base transactionnelle, avec journal d'événements non modifiables par les rôles applicatifs ordinaires, export périodique signé et checkpoints d'intégrité. Une blockchain n'est pas retenue par défaut : elle ajouterait des coûts et des dépendances sans résoudre à elle seule l'identité du signataire, la qualité des données ou la gouvernance.

## 2. Objets et séparation des responsabilités

### 2.1 Enregistrement de clé

Champs minimaux proposés :
- `key_id` : identifiant opaque et stable ;
- `algorithm` : valeur autorisée `Ed25519` ;
- `public_key` : clé publique encodée Base64URL ;
- `fingerprint_sha256` : empreinte recalculée côté serveur ;
- `subject_label` : nom d'organisation ou de personne, uniquement après contrôle ;
- `identity_status` : `unverified`, `pending`, `verified`, `rejected` ;
- `key_status` : `pending`, `active`, `suspended`, `revoked`, `expired` ;
- `valid_from`, `valid_until` : dates de validité de registre ;
- `created_at`, `updated_at` : dates serveur ;
- `verification_method`, `verification_evidence_ref` : références internes minimisées, jamais des pièces d'identité publiques.

Une clé publiée n'est pas automatiquement une identité vérifiée. La clé publique doit être distribuée avec son empreinte par un canal indépendant.

### 2.2 Événements append-only

Chaque changement crée un événement distinct : `KEY_SUBMITTED`, `IDENTITY_VERIFIED`, `KEY_ACTIVATED`, `KEY_SUSPENDED`, `KEY_REVOKED`, `KEY_ROTATED`, `PROOF_REGISTERED`, `CHECKPOINT_PUBLISHED`.

Un événement existant n'est jamais modifié ni supprimé par l'interface d'administration. Une correction est un nouvel événement qui référence l'événement corrigé et explique le motif. Les corrections ne réécrivent pas l'historique.

### 2.3 Enregistrement d'une preuve

Le registre ne reçoit par défaut que :
- identifiant de preuve ;
- version de schéma ;
- empreinte du paquet/manifeste ;
- empreinte du fichier source ;
- empreinte du TRACE ;
- `key_id` et empreinte de la clé ;
- date de réception serveur ;
- statut de vérification technique ;
- étiquette de projet/territoire non directement identifiante, si nécessaire et autorisée.

Ne pas déposer les fichiers CSV bruts, les données individuelles, les coordonnées personnelles, les noms de participants ou les dossiers de santé. Le dépôt d'une preuve n'est pas une validation scientifique.

## 3. Cycle de vie d'une clé

| Transition | Conditions minimales | Effet |
|---|---|---|
| Soumise → En attente | Format Ed25519 correct, empreinte recalculée | Visible comme non vérifiée |
| En attente → Active | Contrôle d'identité terminé et approbation habilitée | Autorisée pour les nouvelles signatures selon politique |
| Active → Suspendue | Signalement crédible ou investigation ouverte | Avertissement immédiat, confiance suspendue |
| Active/Suspendue → Révoquée | Décision documentée et double contrôle | Révocation définitive dans le registre |
| Active → Remplacée | Nouvelle clé enregistrée et relation de rotation validée | Ancienne clé conservée dans l'historique |
| Active → Expirée | Fin de validité atteinte | N'autorise plus de nouvelle signature |

Une révocation n'efface jamais les signatures antérieures. Sans horodatage de confiance, le registre ne peut pas prouver qu'une signature a été créée avant la compromission alléguée. Le vérificateur doit afficher « signature mathématiquement valide, statut temporel de confiance indéterminé » lorsque ce cas se présente.

## 4. Rôles et séparation des pouvoirs

- **Demandeur de clé** : soumet une clé et les informations minimales.
- **Vérificateur d'identité** : examine les justificatifs hors espace public et documente la méthode.
- **Approbateur** : active, suspend ou révoque une clé ; ne peut pas approuver seul une demande qu'il a vérifiée.
- **Auditeur** : lecture des événements et exports, sans pouvoir de modification.
- **Administrateur technique** : maintient le service, sans pouvoir unilatéral de réécrire l'historique.

Les actions sensibles (activation, suspension, révocation, correction d'identité) exigent une séparation des tâches et une journalisation. La procédure d'urgence peut suspendre immédiatement une clé, avec revue indépendante a posteriori.

## 5. API cible — contrat conceptuel

Toutes les routes doivent être servies en HTTPS. Les exemples ci-dessous sont des contrats à implémenter, pas des endpoints déjà disponibles.

- `POST /api/v1/keys` — soumettre une clé publique.
- `GET /api/v1/keys/{key_id}` — obtenir clé, empreinte, statut et période.
- `GET /api/v1/keys/{key_id}/events` — historique public expurgé.
- `POST /api/v1/admin/keys/{key_id}/activate` — activation contrôlée.
- `POST /api/v1/admin/keys/{key_id}/suspend` — suspension.
- `POST /api/v1/admin/keys/{key_id}/revoke` — révocation.
- `POST /api/v1/proofs` — enregistrer les empreintes et métadonnées minimales d'une preuve.
- `GET /api/v1/proofs/{proof_id}` — lire une fiche de preuve publique autorisée.
- `GET /api/v1/revocations` — obtenir un flux signé des révocations.
- `GET /api/v1/checkpoints/latest` — récupérer le dernier checkpoint signé.

Les routes administratives doivent exiger authentification forte, autorisation côté serveur et journalisation. Aucun secret de service ne doit être livré au navigateur.

## 6. Checkpoints et résistance à l'altération

Chaque checkpoint périodique doit inclure :
- numéro séquentiel ;
- date serveur ;
- empreinte de l'événement précédent ;
- racine de Merkle des événements inclus ;
- version de l'algorithme et format canonique ;
- signature du service de registre.

Le registre publie le checkpoint et un paquet de preuves d'inclusion permettant à un vérificateur externe de contrôler qu'un événement appartient à l'état publié. Les checkpoints doivent être exportables et conservés dans au moins un emplacement indépendant contrôlé par l'audit.

Le premier prototype peut utiliser une chaîne de hachage d'événements et des exports signés avant l'ajout d'un arbre de Merkle. La transition doit préserver les identifiants, les séquences et la vérifiabilité historique. Les algorithmes et formats doivent être versionnés.

## 7. Contrôles de sécurité obligatoires

- RLS ou contrôles d'accès équivalents appliqués côté serveur ; aucune confiance dans un simple masquage UI.
- Aucun accès public aux tables internes, justificatifs ou journaux contenant des données personnelles.
- Clés privées de signature du registre conservées hors base de données applicative, idéalement dans un KMS/HSM lorsque le niveau de service le justifie.
- Sauvegardes chiffrées, restauration testée et procédure de rotation des clés du service.
- Limitation de débit, validation stricte des schémas, taille maximale des requêtes et protection contre les rejeux.
- Journalisation des opérations administratives et alertes sur changements sensibles.
- Tests d'autorisation négatifs : utilisateur anonyme, membre non autorisé, vérificateur, approbateur et administrateur.
- Analyse de sécurité indépendante avant ouverture publique.

## 8. Confidentialité et gouvernance

Le registre public doit publier uniquement les données strictement nécessaires à la vérification. Les pièces utilisées pour vérifier une identité restent privées, à accès restreint et avec durée de conservation documentée. Les noms de territoires, projets ou organismes ne doivent être publiés qu'après vérification du risque de réidentification et autorisation appropriée.

Avant déploiement dans un pays, documenter les obligations locales relatives aux données personnelles, à la cybersécurité, à l'hébergement et aux transferts transfrontaliers. Prévoir une procédure de demande de correction, de contestation, d'incident et de retrait des informations non nécessaires, sans effacer les événements d'audit légalement conservés.

## 9. Règles d'affichage du vérificateur

Le vérificateur doit exposer des résultats séparés :
1. **Intégrité du fichier** : correspondance ou non de l'empreinte.
2. **Intégrité du manifeste** : signature cryptographique valide ou invalide.
3. **Confiance dans la clé** : inconnue, non vérifiée, vérifiée, suspendue, révoquée ou expirée.
4. **Fraîcheur temporelle** : date client déclarée, réception serveur ou horodatage tiers, sans les confondre.
5. **Qualité scientifique** : non évaluée par TRUST ; renvoi vers le protocole de validation indépendant.

Interdire les mentions globales « certifié », « données fiables » ou « alerte validée » sur la seule base d'une signature.

## 10. Plan de réalisation par étapes

**Étape A — gouvernance avant code**
- désigner l'entité responsable du registre ;
- nommer les rôles et approbateurs ;
- définir le processus de vérification d'identité ;
- valider politique de confidentialité, conservation et recours ;
- choisir juridiction et hébergement.

**Étape B — pilote privé**
- registre de clés et événements append-only ;
- rôles séparés et journalisation ;
- API de lecture et soumission ;
- tests d'accès et sauvegardes ;
- aucun dépôt public de preuves individuelles.

**Étape C — vérification externe**
- flux de révocation signé ;
- checkpoints et preuves d'inclusion ;
- vecteurs de tests cryptographiques ;
- vérification par une seconde implémentation indépendante ;
- revue de sécurité.

**Étape D — ouverture maîtrisée**
- documentation publique ;
- procédure d'incident et de recours ;
- audit indépendant ;
- suivi de disponibilité et plan de continuité.

## 11. Critères de sortie du pilote

Le pilote n'est acceptable que si :
- aucune clé privée de signataire n'est transmise au registre ;
- un utilisateur non autorisé ne peut ni activer ni révoquer une clé ;
- toute action sensible produit un événement auditable ;
- un événement historique altéré est détecté par vérification du checkpoint ;
- une clé révoquée est affichée comme révoquée, sans effacer l'historique ;
- aucune microdonnée nutritionnelle n'est requise pour vérifier une preuve ;
- les limites temporelles et identitaires sont explicitement affichées ;
- la restauration d'une sauvegarde a été testée.

## 12. Limites et statut

Cette spécification ne signifie pas que le registre existe, qu'une identité a été vérifiée, qu'une clé est actuellement approuvée ou qu'un audit de sécurité a été effectué. Le prototype local TRUST v2 reste expérimental. La canonicalisation actuellement utilisée dans le prototype est une routine personnalisée versionnée ; elle n'est pas déclarée conforme RFC 8785/JCS. Une implémentation multi-langage devra adopter un format canonique standard et des vecteurs de test indépendants avant production.
