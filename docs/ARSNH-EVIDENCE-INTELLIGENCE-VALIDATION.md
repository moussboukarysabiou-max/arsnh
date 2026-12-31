# ARSNH Evidence Intelligence — dossier de validation technique

Date de contrôle : 2027-01-01

## Périmètre contrôlé

- Dépôt : `moussboukarysabiou-max/arsnh`
- Interface : `arsnh-evidence-africa.html`
- Base Supabase : projet ARSNH existant
- Contrôle effectué en lecture seule sur le schéma, les politiques RLS, les index, les déclencheurs et les fonctions SQL.
- Aucun compte utilisateur réel n'a été utilisé pour simuler une session.

## Éléments confirmés

1. La page existe dans le dépôt et initialise Supabase avec une clé publique `sb_publishable`. Aucun secret serveur n'est intégré au script examiné.
2. Les sept tables de base de revue sont présentes : projets, membres, recherches, références, décisions de sélection, arbitrages et journal d'audit.
3. Deux tables complémentaires sont présentes : `arsnh_review_extractions` et `arsnh_review_appraisals`. Elles stockent des versions JSON avec auteur, numéro de révision et repère de source.
4. Les tables de revue ont RLS activé. Les politiques contrôlent l'appartenance au projet et les rôles owner, reviewer, adjudicator et read_only.
5. Le propriétaire initial est créé par un déclencheur après création du projet.
6. Les décisions de sélection sont protégées par un déclencheur qui refuse UPDATE et DELETE.
7. Les index uniques empêchent les doublons DOI exacts normalisés dans un même projet, les décisions multiples d'un même évaluateur pour une référence et une étape, les arbitrages multiples par référence/étape, et les numéros de révision répétés pour un même auteur.
8. Les opérations d'insertion sur les principales tables de revue déclenchent la journalisation d'audit.

## Limites et points à traiter

- Le test avec un compte authentifié réel n'a pas été exécuté : les parcours de connexion, création de projet, invitation, lecture/écriture selon chaque rôle et export restent à valider dans le navigateur.
- La déduplication est fondée sur une correspondance DOI normalisée. Elle ne détecte pas les doublons sans DOI ou les variantes bibliographiques sans DOI.
- Le formulaire d'extraction et celui d'évaluation critique affichent l'historique des versions, mais l'interface actuelle ne propose pas encore un affichage détaillé comparatif des contenus JSON par version.
- Le Passeport de preuve est maintenant intégré à la page et au schéma. La localisation et l'extrait sont enregistrés ; la vérification humaine reste une validation documentaire par un chercheur, elle ne garantit pas à elle seule l'exactitude de l'affirmation.
- Le calcul du résumé PRISMA doit être confronté à des jeux de tests contrôlés, notamment pour les décisions discordantes, les arbitrages et les étapes titre/résumé et texte intégral.
- Le flux d'invitation suppose que le collaborateur possède déjà un compte ARSNH confirmé.
- Les exports JSON/CSV doivent faire l'objet d'un test réel avec plusieurs rôles afin de confirmer les droits d'accès et la complétude des données.

## Plan de validation avant certification

1. Créer un projet test avec un compte propriétaire dédié.
2. Ajouter un évaluateur, un arbitre et un lecteur seule déjà confirmés.
3. Vérifier les autorisations attendues et les refus attendus pour chaque rôle.
4. Importer un petit jeu bibliographique contrôlé comprenant DOI identiques, DOI avec préfixe URL, et références sans DOI.
5. Vérifier les décisions à deux évaluateurs, les désaccords, l'arbitrage et les totaux du résumé PRISMA.
6. Enregistrer deux versions d'extraction et d'évaluation, puis contrôler leur historique et leurs localisateurs.
7. Exporter le dossier et vérifier qu'aucune donnée d'un autre projet n'est présente.
8. Supprimer le projet de test uniquement après validation, selon une procédure de conservation approuvée.

## Mise à jour du 1er janvier 2027

- Onglet « Passeport de preuve » intégré à `arsnh-evidence-africa.html`.
- Formulaires de création d'affirmation et d'association à une référence, avec localisation obligatoire.
- Approbation/rejet et validation humaine limités côté interface et côté base au propriétaire ou à l'arbitre.
- Les nouvelles tables sont incluses dans l'export JSON du projet.
- Vérification du HTML public en direct : onglet, panneau et formulaires retrouvés dans la page publiée. Cette vérification ne remplace pas un test d'authentification ni une écriture réelle.

## Statut

**Audit statique du code et du schéma : réalisé.**  
**Validation fonctionnelle avec comptes utilisateurs : en attente.**  
**Conformité méthodologique PRISMA / outils de risque de biais : à valider par des chercheurs.**  
**Certification de production : non délivrée.**

Ce document distingue explicitement la présence du code et du schéma de leur fonctionnement de bout en bout.
