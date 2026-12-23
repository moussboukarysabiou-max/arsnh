# ARSNH — Spécification du tableau de bord central

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** spécification fonctionnelle — à confronter au schéma Supabase réel avant développement.

## 1. Objectif

Créer un point d'entrée unique après connexion. Le tableau de bord doit présenter uniquement les informations et actions autorisées pour le rôle de l'utilisateur. Il ne doit pas dupliquer les règles métier déjà portées par Supabase.

## 2. Principes non négociables

- Les droits sont vérifiés côté serveur par Supabase/RLS et, si nécessaire, par des fonctions RPC sécurisées. Masquer un bouton dans l'interface ne constitue pas une protection.
- Un apprenant ne voit que ses propres données.
- Un formateur ne voit que les apprenants, groupes et travaux qui lui sont affectés.
- Un responsable ne voit que le périmètre de son département ou de sa responsabilité.
- L'administrateur général dispose des fonctions globales explicitement autorisées.
- Les clés secrètes ne sont jamais placées dans le JavaScript livré au navigateur.
- Les compteurs et graphiques affichent une période, une définition et une date de mise à jour.
- Les états « vide », « chargement », « erreur » et « accès refusé » sont traités explicitement.

## 3. Écran commun

### En-tête
- Logo officiel ARSNH et nom de l'espace.
- Nom d'affichage du compte et rôle issu de la source d'autorité confirmée.
- Indication de la dernière connexion seulement si cette donnée est réellement disponible.
- Accès au profil, à l'aide et à la déconnexion.

### Navigation
- Tableau de bord.
- Formations et modules.
- Évaluations et résultats.
- Attestations.
- Notifications.
- Profil et paramètres.

Les entrées non autorisées ou non encore développées ne doivent pas être affichées comme si elles étaient actives.

## 4. Vue apprenant

Cartes prioritaires :
1. Mes formations actives.
2. Progression par formation.
3. Modules à poursuivre.
4. Évaluations publiées et accessibles.
5. Derniers résultats et nombre de tentatives, selon les règles du parcours.
6. Éligibilité aux attestations pédagogiques, calculée à partir des exigences réelles du parcours.
7. Notifications et annonces pédagogiques.

Actions :
- Reprendre un module.
- Ouvrir une évaluation disponible.
- Consulter le détail d'un résultat.
- Accéder à une attestation déjà émise.
- Mettre à jour les informations de profil autorisées.

Ne jamais afficher une attestation comme acquise avant validation des critères côté serveur.

## 5. Vue formateur

Cartes et listes :
- Formations ou modules attribués.
- Apprenants affectés.
- Travaux à examiner.
- Évaluations à préparer ou à publier, selon permissions.
- Demandes de retour et échéances.

Actions :
- Consulter un apprenant affecté.
- Ajouter un retour pédagogique traçable.
- Consulter les résultats agrégés autorisés.
- Gérer les contenus uniquement si le rôle et les autorisations le permettent.

Le rôle « formateur » ne doit pas hériter automatiquement des droits d'administration.

## 6. Vue responsable pédagogique / responsable de département

- Activité du périmètre autorisé.
- Inscriptions à examiner.
- Parcours et modules relevant du département.
- Évaluations en brouillon, publiées ou clôturées.
- Demandes de validation à traiter.
- Indicateurs agrégés avec dénominateurs explicites.

Toute action sensible doit être confirmée et enregistrée dans un journal d'audit.

## 7. Vue administrateur général

- Nombre de comptes par rôle et statut.
- Inscriptions et activité pédagogique.
- Évaluations publiées et tentatives.
- Validations et attestations.
- Alertes techniques et opérations en attente.
- Journal d'audit filtrable.

Ne pas afficher de données nominatives dans les graphiques globaux lorsque des agrégats suffisent. Les exports doivent respecter les mêmes autorisations que les écrans.

## 8. Modèle de données à confirmer

Avant le développement, vérifier dans la base active les objets existants qui correspondent aux besoins suivants :

| Besoin | Objet à rechercher / confirmer |
|---|---|
| Rôle et statut | table d'autorité des rôles |
| Profil | table de profils |
| Catalogue | cours et modules |
| Inscription | inscriptions et statut |
| Progression | événements, validations ou progression calculée |
| Évaluation | évaluations publiées |
| Résultats | tentatives et scores |
| Attestation pédagogique | attestations de formation |
| Journal d'audit | journal d'actions sensibles |
| Affectation formateur | relation formateur–cours / groupe / apprenant |

Les noms de tables ne sont pas imposés par ce document. Le code doit utiliser les objets réellement présents, pas créer des doublons à partir de cette liste.

## 9. États et messages d'interface

- Chargement : « Chargement de votre espace… »
- Aucun contenu : « Aucun élément à afficher pour le moment. »
- Accès refusé : « Votre compte ne dispose pas de l'autorisation nécessaire. »
- Erreur réseau : « Impossible de charger les informations. Vérifiez votre connexion puis réessayez. »
- Données indisponibles : préciser ce qui manque sans afficher de fausses valeurs à zéro.
- Session expirée : proposer une reconnexion sans perdre silencieusement un travail non enregistré.

## 10. Critères d'acceptation

### Sécurité
- Un apprenant A ne peut pas lire les données de l'apprenant B en modifiant une requête ou un identifiant.
- Un formateur ne peut pas accéder à un apprenant non affecté.
- Un compte sans rôle actif ne peut pas ouvrir les fonctions protégées.
- Les opérations sensibles sont vérifiées côté serveur.
- Aucun secret n'est présent dans le bundle client.

### Fonctionnel
- Chaque carte renvoie vers une page existante et autorisée.
- Les compteurs concordent avec les données sources.
- Les règles d'éligibilité aux attestations sont identiques à celles appliquées côté serveur.
- Les erreurs et états vides sont compréhensibles.
- Les vues sont utilisables sur mobile et ordinateur.

### Non-régression
- Connexion, inscription, récupération de compte, évaluations, résultats et attestations existants restent fonctionnels.
- Les pages publiques et le menu existant restent accessibles.
- Toute modification est testée avec des comptes de rôles différents avant publication.

## 11. Plan de réalisation

1. Exécuter le diagnostic SQL en lecture seule et conserver les résultats.
2. Vérifier les pages et scripts actuellement utilisés par l'espace pédagogique.
3. Établir une matrice réelle rôle × action × table/RPC.
4. Concevoir la requête de synthèse minimale, idéalement côté serveur et limitée au compte courant.
5. Intégrer la vue apprenant en premier.
6. Tester les parcours et la sécurité.
7. Étendre aux formateurs, responsables et administrateurs.
8. Documenter les limites et la version livrée.

**Aucune migration SQL n'est incluse dans cette spécification.**
