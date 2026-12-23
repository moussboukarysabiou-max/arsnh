# ARSNH — Cahier des charges de la Communauté scientifique

**Version :** 1.0  
**Date :** 23 décembre 2026  
**Statut :** spécification fonctionnelle et institutionnelle. Les fonctionnalités décrites ne sont pas réputées opérationnelles tant qu'elles ne sont pas développées, testées et déployées.

## 1. Finalité

La Communauté scientifique ARSNH est un espace numérique de mise en relation, de partage de connaissances et de collaboration dans les domaines de la nutrition humaine, de la santé publique, des sciences alimentaires et des disciplines connexes.

Elle complète les espaces de formation, de recherche, de veille, de données et de gestion des attestations. Elle ne remplace pas les universités, ordres professionnels, organismes d'accréditation ou institutions nationales.

## 2. Publics concernés

- Apprenants inscrits aux parcours ARSNH.
- Chercheurs et enseignants-chercheurs.
- Professionnels de nutrition, santé publique et agroalimentaire.
- Encadreurs et responsables de projets.
- Institutions et partenaires autorisés.

L'affichage d'un statut doit refléter une information vérifiée. Un compte utilisateur ne constitue pas, à lui seul, une preuve de diplôme, de titre ou d'emploi.

## 3. Espaces fonctionnels

### 3.1 Annuaire scientifique
Profil avec nom affiché, courte biographie, pays ou région déclaré, affiliation facultative, domaines de compétence, publications publiques et coordonnées professionnelles facultatives. Chaque membre choisit les informations visibles. Aucun numéro personnel ni adresse privée ne doit être rendu public par défaut.

### 3.2 Groupes et axes de recherche
Groupes thématiques : nutrition maternelle et infantile, diversité alimentaire, malnutrition, sécurité alimentaire, épidémiologie nutritionnelle, systèmes alimentaires, méthodes quantitatives, nutrition clinique et autres axes validés.

Chaque groupe possède une description, des objectifs, un responsable, des règles de participation, des ressources et des activités. L'appartenance à un groupe n'est pas une certification de compétence.

### 3.3 Projets collaboratifs
Fiche de projet : titre, résumé, question, objectifs, pays/zone, équipe, responsable, statut, calendrier, livrables, méthodes, références et besoins de collaboration. Les protocoles et données sensibles ne sont pas publics par défaut.

### 3.4 Séminaires et événements
Calendrier, appel à communications, programme, intervenants, inscription, modalités d'accès et ressources après événement. Les dates, intervenants et attestations doivent être validés avant publication.

### 3.5 Publications et productions
Références bibliographiques, DOI ou URL vérifiable, auteurs, année, type de production et résumé. Distinguer article évalué par les pairs, prépublication, mémoire, rapport, communication et document pédagogique. Ne jamais présenter une prépublication comme un article publié.

### 3.6 Opportunités
Appels à projets, bourses, formations, stages, conférences et emplois. Chaque annonce indique l'organisme source, le lien officiel, la date de publication, la date limite et la date de dernière vérification. Les annonces expirées sont archivées ou clairement signalées.

### 3.7 Forum scientifique modéré
Questions méthodologiques, discussions de littérature et échanges professionnels. Règles : respect, argumentation, références vérifiables, confidentialité, absence de conseil médical individuel et interdiction de publier des données personnelles ou dossiers patients.

### 3.8 Mentorat et encadrement
Mise en relation facultative, sur accord mutuel, avec domaine, disponibilité, objectifs et règles d'encadrement. L'espace ne garantit pas une supervision universitaire officielle ni une validation de mémoire par une institution extérieure.

## 4. Parcours utilisateur

1. L'utilisateur se connecte avec le système de compte ARSNH existant.
2. Il consulte et complète les éléments facultatifs de son profil.
3. Il accepte la charte et choisit les paramètres de visibilité.
4. Il rejoint un groupe ou demande à participer à un projet.
5. Les responsables examinent les demandes selon des critères publiés.
6. Il participe aux activités autorisées.
7. Il peut signaler un contenu ou demander la correction/suppression d'informations selon la politique de conservation.

Ne pas créer un second compte indépendant si Supabase Auth existant peut être réutilisé.

## 5. Rôles et autorisations

- Visiteur : consultation des contenus publics.
- Membre : gestion de son profil et participation aux espaces ouverts.
- Responsable de groupe : modération et gestion du groupe qui lui est attribué.
- Responsable de projet : gestion des membres et contenus du projet.
- Modérateur : traitement des signalements et contenus.
- Éditeur scientifique : revue des publications et annonces.
- Administrateur : administration technique et attribution contrôlée des rôles.

Les rôles doivent être vérifiés côté serveur et appliqués par RLS. Ne jamais faire confiance à un rôle fourni uniquement par le navigateur ou stocké dans localStorage. Toute attribution de rôle privilégié doit être auditée.

## 6. Modèle de données conceptuel

À confronter au schéma Supabase réel avant toute migration :
- community_profiles ;
- community_visibility_settings ;
- community_groups ;
- community_group_members ;
- research_projects ;
- project_members ;
- scientific_events ;
- event_registrations ;
- publication_records ;
- opportunity_announcements ;
- discussion_topics ;
- discussion_posts ;
- content_reports ;
- moderation_actions ;
- community_audit_log.

Réutiliser les tables d'identité et de rôle existantes. Ne pas dupliquer les profils ni les comptes Auth. Toute migration doit être non destructive, testée et précédée d'un diagnostic du schéma.

## 7. Confidentialité et sécurité

- Profil privé par défaut pour les champs sensibles ou personnels.
- Contrôle de visibilité explicite par champ ou catégorie.
- RLS sur chaque table exposant des données privées.
- Vérification des droits côté serveur.
- Validation et assainissement des contenus saisis.
- Limitation des abus et protection contre le spam.
- Journal des actions de modération.
- Procédure de signalement, recours et correction.
- Aucune donnée de patient, participante ou participante de recherche identifiable dans les espaces communautaires.
- Pas de partage public automatique de fichiers de recherche.

## 8. Charte de conduite scientifique

Les membres s'engagent à :
1. citer les sources utilisées ;
2. distinguer faits, hypothèses et opinions ;
3. ne pas fabriquer références, DOI, résultats ou affiliations ;
4. respecter les auteurs, participants et droits de propriété intellectuelle ;
5. ne pas diffuser de données confidentielles ;
6. déclarer les conflits d'intérêts pertinents ;
7. corriger les erreurs signalées de bonne foi ;
8. éviter les propos discriminatoires, harcèlement et attaques personnelles ;
9. respecter les règles de bonne conduite et d'intégrité scientifique ;
10. ne pas présenter une opinion personnelle comme position officielle de l'ARSNH.

## 9. Modération et qualité éditoriale

Cycle de traitement :
- signalement documenté ;
- examen par un modérateur habilité ;
- décision proportionnée et motivée ;
- notification à l'auteur lorsque possible ;
- possibilité de recours ;
- conservation limitée du journal selon la politique de confidentialité.

Les contenus scientifiques officiels (rapports, bulletins, annonces institutionnelles) nécessitent une validation éditoriale distincte des messages du forum.

## 10. Indicateurs de suivi

Indicateurs internes possibles :
- membres actifs sur une période définie ;
- profils complétés volontairement ;
- groupes actifs ;
- projets collaboratifs ouverts ;
- événements publiés et taux de participation ;
- publications vérifiées ajoutées ;
- annonces encore valides ;
- délai de traitement des signalements.

Ces indicateurs mesurent l'activité de la plateforme, pas la qualité scientifique individuelle ni l'impact nutritionnel.

## 11. Tests d'acceptation

1. Un membre ne peut modifier que son propre profil.
2. Les champs privés ne sont pas visibles par un visiteur.
3. Un responsable ne gère que les groupes/projets qui lui sont attribués.
4. Un membre ne peut pas s'attribuer un rôle privilégié.
5. Un contenu signalé suit un processus de modération traçable.
6. Une annonce expirée est clairement identifiée.
7. Une publication non évaluée par les pairs est correctement qualifiée.
8. Les fichiers privés ne sont pas accessibles par URL publique.
9. Les comptes existants fonctionnent sans recréation.
10. Les parcours principaux sont testés sur ordinateur et mobile.

## 12. Plan de mise en œuvre

**Phase 0 — Diagnostic.** Inventaire des tables Auth/profiles/roles existantes, politiques RLS, pages et navigation. Aucune migration avant ce diagnostic.

**Phase 1 — Fondation.** Réutilisation de l'authentification, profil membre, préférences de visibilité et charte.

**Phase 2 — Groupes.** Création et gestion des groupes thématiques, demandes d'adhésion et rôles limités.

**Phase 3 — Projets.** Fiches projets, membres, documents non sensibles et journal d'activité.

**Phase 4 — Événements et publications.** Agenda, inscriptions et registre bibliographique vérifié.

**Phase 5 — Opportunités et forum.** Annonces sourcées, discussions et modération.

**Phase 6 — Mentorat et indicateurs.** Déploiement après évaluation des besoins, de la sécurité et de la capacité de modération.

## 13. Critère de mise en production

La communauté ne doit être déclarée opérationnelle qu'après :
- diagnostic du schéma Supabase ;
- migrations non destructives ;
- politiques RLS testées avec plusieurs rôles ;
- tests d'accès direct et de contournement ;
- tests des parcours de connexion existants ;
- charte et politique de confidentialité publiées ;
- modération attribuée à des responsables identifiés ;
- vérification mobile et accessibilité.

**Principe directeur :** une communauté scientifique utile repose d'abord sur la confiance, l'intégrité, la confidentialité et la qualité des échanges.
