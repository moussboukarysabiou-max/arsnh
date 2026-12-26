# ARSNH — Académie de Recherche en Nutrition Humaine

Plateforme institutionnelle et scientifique indépendante à vocation africaine.

- **Site public :** https://moussboukarysabiou-max.github.io/arsnh/
- **Portail central :** https://moussboukarysabiou-max.github.io/arsnh/portail-arsnh.html
- **Dépôt :** https://github.com/moussboukarysabiou-max/arsnh
- **Branche de publication :** `main`
- **Langue de l’interface :** français
- **Identité visuelle :** vert profond `#173b32`, vert secondaire `#28634d`, or `#d8a94e`; logo `logo_EwMO.svg`.

## Organisation de la plateforme

Le portail central classe les pages et outils en huit pôles :
1. Institution et gouvernance
2. Formation et pédagogie
3. Recherche scientifique
4. Données, statistiques et méthodes
5. Nutrition humaine et santé
6. IA et transformation numérique
7. Documentation et connaissances
8. Expertise et services

Le répertoire du portail donne accès aux pages principales et aux sous-modules présents dans le dépôt. La navigation rapide globale permet de revenir à la page précédente, à l’accueil ou au portail central.

## Principaux ensembles fonctionnels

- Formation, modules pédagogiques, espace apprenant et attestations.
- Recherche bibliographique, veille, revue systématique et outils de méthodologie.
- Data Hub, OAIN DATA, répertoire panafricain et ressources DHS/MICS.
- Laboratoire de données, analyses statistiques et outils nutritionnels.
- Assistants et studios IA, outils professionnels et prestations ARSNH Services.
- Documentation, bibliothèques et centre de connaissances.

## Développement et publication

Le site est hébergé par GitHub Pages. Les modifications de la branche `main` déclenchent les workflows de publication configurés dans le dépôt. Vérifier leur état dans l’onglet Actions avant d’annoncer une mise en production.

Pour contribuer :
1. Examiner les fichiers et dépendances concernés.
2. Préserver les URL et fonctionnalités existantes.
3. Ne jamais placer de secrets ou de clés privées dans les fichiers publics.
4. Tester les parcours, les liens et l’affichage mobile.
5. Vérifier le déploiement après le commit.

## Sécurité et cadre institutionnel

- Ne jamais attribuer un rôle administrateur par une simple variable ou un contrôle côté navigateur.
- Les données personnelles, pédagogiques et administratives doivent être protégées côté serveur et par les politiques RLS Supabase.
- Ne jamais exposer les clés secrètes dans le dépôt.
- Les sources scientifiques, chiffres et références doivent être vérifiables.
- Les niveaux pédagogiques internes éventuellement désignés « Master » ou « Doctorat » sont des niveaux internes à l’ARSNH ; ils ne constituent pas des diplômes d’État, grades universitaires reconnus, accréditations ou équivalences officielles.
- La présence d’une page dans le dépôt ne prouve pas que son service distant, sa base de données ou toutes ses fonctions sont opérationnels.

## Documents de pilotage

- `PLAN-EVOLUTION-ARSNH.md` : plan d’évolution et critères de qualité.
- `SCHEMA-DIRECTEUR-ET-PLAN-FINALISATION-ARSNH.md` : architecture fonctionnelle et parcours utilisateurs.
- `ARCHITECTURE-GENERALE-ARSNH.md` : architecture de navigation, règles d’organisation et registre des pôles.
