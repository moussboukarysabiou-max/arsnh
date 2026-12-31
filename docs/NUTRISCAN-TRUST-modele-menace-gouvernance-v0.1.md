# NUTRISCAN TRUST — Modèle de menace et gouvernance des preuves

## Actifs à protéger
- Fichier source et empreinte du fichier.
- Journal TRACE et paramètres d'analyse.
- Manifeste, signature et clé publique.
- Identité organisationnelle du signataire.
- Métadonnées de preuve et données nutritionnelles potentiellement sensibles.

## Acteurs et capacités
- Utilisateur honnête pouvant commettre une erreur de manipulation.
- Utilisateur malveillant pouvant modifier un CSV ou un JSON.
- Tiers pouvant remplacer un fichier ou une clé publique.
- Administrateur d'un futur registre pouvant altérer ou supprimer des entrées.
- Attaquant ayant accès au poste ou au navigateur et pouvant tenter d'extraire une clé.

## Frontières de confiance
1. La collecte terrain n'est pas authentifiée par le hash.
2. Le navigateur de génération est une frontière non fiable si le poste est compromis.
3. La clé publique doit être obtenue par un canal de confiance distinct du paquet signé.
4. Le registre, s'il existe, doit être contrôlé et audité indépendamment.

## Règles d'affichage
Ne jamais confondre :
- intégrité du fichier : hash identique ;
- intégrité du manifeste : hash et signature valides ;
- identité : clé rattachée à une organisation après vérification externe ;
- fraîcheur : horodatage fiable ou checkpoint ;
- qualité scientifique : méthode, données et validation scientifique.

Un paquet peut être intègre et signé tout en contenant des données erronées, biaisées ou non représentatives.

## Données et confidentialité
- Ne pas téléverser de microdonnées par défaut.
- Minimiser les champs d'identification et appliquer la pseudonymisation lorsque nécessaire.
- Séparer registre public de preuves et stockage privé des données.
- Définir durées de conservation, contrôle d'accès, journalisation et procédure de violation avant déploiement.
- Faire examiner les obligations applicables dans chaque pays d'exploitation.

## Décision de sécurité
La version v1 est une preuve d'intégrité locale. TRUST 2.0 dispose d'un prototype expérimental local de signature Ed25519 et de vérification indépendante ; il n'est pas certifié et n'a pas encore subi de recette navigateur multi-plateforme ni d'audit de sécurité. Le schéma du registre privé est une proposition documentaire non déployée : aucune identité n'est vérifiée, aucune révocation effective ni aucun checkpoint ne sont publiés. La signature ne valide jamais la qualité scientifique des données.
