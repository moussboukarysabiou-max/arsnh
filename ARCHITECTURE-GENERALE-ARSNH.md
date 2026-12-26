# ARSNH — Architecture générale de la plateforme

**Version :** 1.1  
**Date :** 26 décembre 2026  
**Statut :** architecture de navigation et de présentation déployable progressivement.

## 1. Principes

- Une porte d’entrée centrale, des pôles clairement identifiés et des pages spécialisées conservées.
- Aucun retrait de fonctionnalité lors d'une réorganisation de navigation.
- Les URL existantes sont conservées pour limiter les liens cassés et les pertes de référencement.
- L'IA est un ensemble transversal, pas le seul objet de l'Académie.
- Les informations scientifiques doivent être sourcées, datées et traçables.
- Les parcours administratifs et les données privées restent soumis à leurs contrôles d'accès propres.

## 2. Architecture en huit pôles

| Pôle | Fonction | Pages et familles principales |
|---|---|---|
| Institution & gouvernance | Identité, mission, charte, contacts | Accueil, À propos, domaines, charte, contact |
| Formation & pédagogie | Formation, progression, évaluation | Formations, modules, Skills, espace pédagogique, attestations |
| Recherche scientifique | Production et examen des preuves | Recherche, protocoles, PRISMA, extraction, critique, bibliographie, veille |
| Données, statistiques & méthodes | Sources, qualité, analyses | Data Hub, OAIN DATA, laboratoire, DHS/MICS, calcul, répertoire |
| Nutrition humaine & santé | Référentiels et outils disciplinaires | Encyclopédie, anthropométrie, diversité alimentaire, indicateurs |
| IA & transformation numérique | Assistance et productivité | ACSP, AI Academy, Toolbox, assistants et studios |
| Documentation & connaissances | Diffusion et capitalisation | Centre de connaissances, bibliothèques, documentation, ressources |
| Expertise & services | Prestations et accompagnement | Expertise, catalogue, commandes, devis, gestion commerciale |

## 3. Navigation globale

- Accueil : présentation institutionnelle et accès d'orientation.
- Menu principal : accès courts vers les fonctions les plus demandées.
- Portail central : annuaire structuré des pôles et sous-modules.
- Navigation rapide : retour contextuel, portail central et accueil.
- Les pages conservent leur URL historique tant qu'une migration d'URL n'a pas été planifiée et testée.

## 4. Règles de classement

1. Une page possède un pôle principal ; les liens croisés sont permis lorsque l'usage le justifie.
2. Les modules de cours détaillés restent rattachés au pôle Formation.
3. Les outils OAIN DATA restent rattachés au pôle Données et méthodes ; les écrans d'administration ne sont pas des accès publics par défaut.
4. Les outils IA professionnels sont regroupés sous IA et transformation numérique, tandis que les services commerciaux restent sous Expertise et services.
5. Les pages de vérification d'attestation peuvent être publiques ; la gestion administrative doit être protégée.
6. Les pages de configuration, de diagnostic et d'administration ne doivent pas être rendues accessibles sans authentification et autorisation.

## 5. Gouvernance technique

- GitHub Pages diffuse les pages statiques publiques.
- Supabase Auth et les politiques RLS doivent être la source d'autorité pour les fonctions et données privées.
- Les secrets d'API restent côté serveur ou dans un gestionnaire de secrets.
- Les scripts globaux doivent être uniques, idempotents et compatibles avec les pages qui ne possèdent pas le composant concerné.
- Les mises à jour du service worker doivent être versionnées et testées.
- Toute évolution doit conserver une trace du commit et des tests réalisés.

## 6. État du premier chantier

- Portail central : créé et relié à l'accueil.
- Menu principal : raccourci vers les accès prioritaires et le portail complet.
- Répertoire des pôles : huit pôles structurés.
- Liens de navigation : les destinations doivent être vérifiées à chaque évolution.
- Navigation globale : lien vers le portail central ajouté au script commun.
- Script du menu commun : doublon de gestion d'événement supprimé.
- Sécurité Supabase, tests de rôles, parcours d'attestation, intégrité de chaque service IA et disponibilité des API : audits distincts à conduire ; non certifiés par la seule architecture de navigation.

## 7. Critères de clôture

- Toutes les pages publiques pertinentes ont un point d'accès depuis le portail ou un parcours parent.
- Aucun lien historique utile n'est perdu.
- Les accès administratifs restent soumis à authentification et autorisation.
- Le portail et les pages principales sont utilisables sur mobile.
- Le déploiement GitHub Pages est confirmé par un workflow réussi et une vérification du site publié.
