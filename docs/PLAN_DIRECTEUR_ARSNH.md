# Plan directeur de développement — ARSNH

**Version :** 1.0  
**Date :** 21 décembre 2026  
**Dépôt :** `moussboukarysabiou-max/arsnh`  
**Publication :** GitHub Pages — `https://moussboukarysabiou-max.github.io/arsnh/`

## 1. Ambition et principes non négociables

Faire de l'Académie de Recherche en Nutrition Humaine (ARSNH) une plateforme scientifique africaine francophone de référence, utile aux étudiants, enseignants, chercheurs, professionnels de santé, décideurs publics et organisations intervenant dans la nutrition, l'alimentation et la santé publique.

La plateforme doit apporter une valeur concrète dès la première visite : apprendre, rechercher, calculer, analyser, consulter des données, accéder à des ressources fiables, collaborer et suivre des activités scientifiques.

Principes de réalisation :
- **Préservation :** aucune page, donnée, fonction, identité visuelle ou outil existant ne doit être supprimé ou remplacé sans nécessité démontrée et validation.
- **Exactitude scientifique :** distinguer les recommandations officielles, les résultats de recherche, les opinions et les contenus pédagogiques. Citer les sources, organismes, dates, versions et limites.
- **Traçabilité :** afficher les références et dates de mise à jour ; journaliser les opérations administratives sensibles.
- **Sécurité :** appliquer le moindre privilège, protéger les secrets, contrôler les accès, valider les entrées et limiter les données personnelles.
- **Accessibilité :** français clair, navigation clavier, contrastes lisibles, adaptation mobile et faible consommation de données.
- **Transparence institutionnelle :** les formations et certificats internes de l'ARSNH ne doivent jamais être présentés comme des diplômes d'État, grades universitaires ou équivalences officiellement reconnus.
- **Progressivité :** auditer, sauvegarder, modifier un périmètre limité, tester, publier et vérifier avant de poursuivre.

## 2. Publics et besoins à couvrir

1. Étudiants en nutrition, diététique, santé publique, sciences biomédicales et sciences des aliments.
2. Enseignants, encadreurs, formateurs et responsables pédagogiques.
3. Chercheurs, doctorants, équipes de recherche et lecteurs scientifiques.
4. Nutritionnistes, diététiciens, médecins, infirmiers, sages-femmes et agents communautaires.
5. Responsables de programmes, ONG, ministères, directions nationales et partenaires techniques.
6. Analystes de données, statisticiens, épidémiologistes et gestionnaires de systèmes d'information.
7. Institutions africaines, réseaux professionnels, laboratoires et partenaires de coopération.

## 3. Architecture fonctionnelle cible

### A. Portail institutionnel
- Présentation de l'ARSNH, vision, mission, valeurs, gouvernance, équipe et départements.
- Domaines d'intervention, actualités, agenda, appels à contributions et rapports institutionnels.
- Partenariats, collaborations, adhésion ou participation aux activités.
- Contact institutionnel, formulaire protégé, politique de confidentialité, mentions légales et conditions d'utilisation.
- Pages dédiées aux projets, publications, événements et réalisations vérifiables.

### B. Académie numérique et enseignements
- Catalogue organisé par domaines, niveaux pédagogiques et compétences.
- Parcours progressifs, objectifs mesurables, prérequis, cours détaillés, illustrations, études de cas et références.
- Travaux dirigés, travaux pratiques, protocoles de terrain, exercices corrigés et évaluations.
- Banque de QCM avec correction expliquée, barèmes, suivi des acquis et historique de progression.
- Supports téléchargeables accessibles (PDF, DOCX, XLSX, présentations et jeux de données pédagogiques).
- Domaines à couvrir : nutrition fondamentale et métabolisme ; physiologie et physiopathologie nutritionnelles ; nutrition du cycle de vie ; nutrition maternelle, du nourrisson et du jeune enfant ; allaitement et alimentation complémentaire ; évaluation de l'état nutritionnel ; malnutrition aiguë et chronique ; prévention et prise en charge selon les protocoles en vigueur ; nutrition et maladies non transmissibles ; VIH et nutrition ; tuberculose et nutrition ; nutrition clinique et diététique thérapeutique ; santé publique et épidémiologie nutritionnelle ; sécurité alimentaire et nutritionnelle ; diversité et qualité des régimes ; sciences et technologie des aliments ; tables de composition ; hygiène, microbiologie et toxicologie alimentaires ; agriculture, systèmes alimentaires, climat et nutrition ; méthodes de recherche ; biostatistique ; gestion, visualisation et gouvernance des données ; éthique et rédaction scientifique.
- Les niveaux « Master » et « Doctorat » désignent des niveaux internes de formation de l'ARSNH et non des diplômes ou grades reconnus par l'État.

### C. Recherche scientifique et ARSNH Search
- Recherche documentaire interrogeant des sources identifiées (notamment PubMed, Europe PMC, OpenAlex et Crossref lorsque disponibles).
- Filtres par thème, période, type de document, population, pays/région et source.
- Fiches de lecture, gestion de références, stratégies de recherche reproductibles et export bibliographique.
- Aide à la formulation de questions, objectifs, hypothèses, protocoles et plans d'analyse.
- Méthodologie : plans d'étude, échantillonnage, calcul de taille, biais, confusion, validité, qualité des mesures et éthique.
- Distinction explicite entre recherche de références, accès au texte intégral et disponibilité réelle d'un document.
- Aucune référence, citation, donnée ou conclusion scientifique ne doit être inventée.

### D. Laboratoire des données
- Import contrôlé CSV/XLSX, dictionnaire de variables et aperçu des données.
- Contrôle qualité, doublons, valeurs manquantes, plages plausibles, cohérence logique et journal des transformations.
- Nettoyage reproductible sans écraser le fichier source.
- Analyses descriptives, tableaux croisés, tests paramétriques et non paramétriques, intervalles de confiance et tailles d'effet.
- Vérification des conditions d'application, choix justifié des tests, correction des comparaisons multiples et interprétation prudente.
- Visualisations, tableaux de résultats, exports et rapports méthodologiques.
- Séparation des données d'exemple et des données réelles ; protection des données sensibles et anonymisation.

### E. Boîte à outils scientifiques
- Calculs épidémiologiques et biostatistiques : prévalence, incidence, proportions, IC, tailles d'échantillon, puissance et tests usuels.
- Outils nutritionnels : IMC, besoins et apports selon références clairement indiquées, diversité alimentaire, scores et indicateurs.
- Évaluation anthropométrique : standards OMS applicables, âge exact, sexe, unités, plausibilité, limites et références.
- Outils de terrain : dictionnaires, formulaires modèles, plans de collecte, listes de contrôle et guides de supervision.
- Chaque outil doit afficher formule, hypothèses, unités, population d'application, source/version, limites et exemples de vérification.
- Les outils d'aide ne remplacent pas le jugement clinique ni les protocoles nationaux applicables.

### F. ARSNH Data Hub et répertoire panafricain
- Répertoire multi-pays des institutions, portails, enquêtes, bases statistiques et jeux de données.
- Couverture des 54 pays africains, avec codes ISO corrects et filtres régionaux.
- Sources à documenter selon disponibilité : FAO/FAOSTAT, OMS, UNICEF, PAM, Banque mondiale, DHS, MICS, HDX, Africa CDC, WAHO/OOAS, CILSS, AGRHYMET, CORAF, IFPRI et instituts nationaux de statistique.
- Pour chaque source : organisme producteur, couverture géographique, période, indicateurs, fréquence, accès, licence, lien officiel, date de vérification et limites.
- Ne jamais confondre un catalogue de liens avec une base de données hébergée ou une API effectivement connectée.

### G. Publications, bibliothèque et veille
- Bibliothèque structurée par discipline, type de ressource, langue, public et niveau.
- Guides techniques, normes, protocoles, rapports, articles, thèses, outils et supports pédagogiques.
- Veille scientifique et institutionnelle datée, avec source primaire, résumé fidèle et lien vers l'original.
- Contrôle des droits d'auteur, licences et conditions de réutilisation.
- Archives et historique des mises à jour.

### H. Espace institutionnel et attestations
- Authentification, rôles et autorisations administratives.
- Gestion des demandes, examen, approbation, rejet, révocation et journal d'audit.
- Numérotation unique, génération PDF, QR code et vérification publique.
- Les attestations doivent décrire exactement la contribution reconnue.
- Signature manuscrite et cachet officiel ne doivent être présentés comme authentiques que si les éléments originaux ont été fournis et autorisés. Un QR code n'est pas une signature électronique qualifiée.
- Prévoir une procédure de sauvegarde, de restauration et de gestion des incidents.

### I. Communauté, collaboration et rayonnement
- Appels à projets, séminaires, webinaires, conférences et ateliers.
- Soumission d'articles, résumés, posters et propositions de communication.
- Annuaire institutionnel uniquement sur base légale et avec consentement approprié.
- Espaces collaboratifs et échanges, si les capacités techniques et la modération sont garanties.
- Partenariats universitaires, hospitaliers, ministériels, associatifs et régionaux.

### J. Expérience numérique
- Site responsive, navigation cohérente, recherche transversale et liens internes vérifiés.
- PWA installable, mises à jour contrôlées et stratégie hors connexion documentée.
- Performance sur téléphones modestes et réseaux lents.
- Accessibilité, sécurité, sauvegardes, observabilité et tests de non-régression.
- Pages d'erreur utiles, états de chargement, messages compréhensibles et solutions de reprise.

## 4. Inventaire initial observé dans le dépôt

Les fichiers suivants ont été retrouvés sur la branche principale lors de l'audit du 21 décembre 2026 :
- Portail : `index.html`, `a-propos.html`, `contact.html`, `recherche.html`.
- Enseignement : `formations.html`, `enseignements.html`, `academie-arsnh.html`, `skills.html`, ainsi que des pages de modules.
- Recherche et ressources : `recherche-scientifique.html`, `ressources.html`, `acsp.html`.
- Données et calcul : `laboratoire-donnees.html`, `data-hub.html`, `outils-calcul.html`, `boite-a-outils.html`, `evaluation-anthropometrique.html`, `diversite-alimentaire.html`.
- Attestations : `plateforme-attestations.html`, `verifier-attestation.html`, `supabase-verification-attestations.sql`.
- PWA : `manifest.json`, `service-worker.js`, icônes et logo.

Cet inventaire confirme une base déjà riche, mais ne constitue pas une validation fonctionnelle de chaque page, outil, API, règle de sécurité ou lien externe.

## 5. Constats techniques à traiter

1. Le README actuel décrit encore un ancien prototype statique et ne reflète plus correctement les fonctionnalités présentes. Il doit être actualisé après inventaire complet.
2. La page d'accueil référence plusieurs sections et pages spécialisées : chaque destination doit être testée automatiquement afin d'éviter les liens morts.
3. Le dépôt contient des pages volumineuses et des outils autonomes ; toute refonte transversale doit éviter les régressions et tenir compte des performances mobiles.
4. Le service worker utilise une stratégie réseau prioritaire et met en cache les pages visitées, mais son pré-cache initial est limité à la racine et au manifeste. La couverture hors connexion doit être testée et améliorée prudemment.
5. La cohérence des intitulés institutionnels, du menu, des pieds de page, des métadonnées et des liens retour doit être auditée page par page.
6. Les fonctions connectées (Supabase, services tiers, API, formulaires) doivent être vérifiées séparément de la seule présence de leur interface.

## 6. Plan d'exécution par lots

### Lot 0 — Sécurisation et cartographie
- Capturer l'état de référence de la branche principale et conserver les commits existants.
- Établir l'inventaire des fichiers, liens internes, scripts, dépendances externes et points d'entrée.
- Identifier les pages dupliquées, les pages orphelines et les incohérences de navigation.
- Définir une liste de tests de non-régression.

### Lot 1 — Socle institutionnel et navigation
- Harmoniser identité, menu, pied de page, titres, métadonnées et liens retour sans supprimer de contenu.
- Construire une navigation par grands domaines et un répertoire central des services.
- Ajouter recherche transversale, plan du site, pages de confidentialité et informations institutionnelles nécessaires.

### Lot 2 — Fiabilité technique
- Vérifier PWA, installation, cache, actualisation, fonctionnement hors ligne et gestion des erreurs.
- Contrôler les dépendances externes, les formulaires, les API, les droits et la sécurité.
- Mettre en place des tests automatisés de liens, de scripts et de pages clés.

### Lot 3 — Enseignements et compétences
- Auditer les 36 modules et les 12 Skills.
- Compléter chaque cours avec objectifs, prérequis, contenu scientifique approfondi, cas, TD, TP, évaluations, corrigés, références et supports téléchargeables.
- Vérifier l'exactitude des seuils, définitions et recommandations selon les sources officielles en vigueur.

### Lot 4 — Recherche, bibliothèque et veille
- Fiabiliser les connecteurs documentaires, filtres, citations, exports et notices.
- Développer les outils de méthodologie, de rédaction et de gestion bibliographique.
- Organiser les ressources et la veille avec dates et sources traçables.

### Lot 5 — Données, statistiques et outils
- Tester chaque formule avec des jeux de données de référence.
- Documenter les méthodes, hypothèses, unités et limites.
- Renforcer les exports, la reproductibilité, la confidentialité et la qualité des rapports.

### Lot 6 — Data Hub africain
- Normaliser les pays, organismes, indicateurs, licences et métadonnées.
- Vérifier chaque lien officiel et distinguer les sources actives des ressources archivées.
- Ajouter une couverture progressive et mesurable de tous les pays africains.

### Lot 7 — Administration, attestations et communauté
- Auditer les rôles, politiques RLS, journaux, numérotation, vérification et génération PDF.
- Tester les scénarios d'approbation, rejet, révocation et panne.
- Ajouter les espaces communautaires uniquement avec gouvernance et modération adaptées.

### Lot 8 — Validation de référence et amélioration continue
- Tests multi-navigateurs, mobile, accessibilité, performance, sécurité et sauvegarde.
- Relecture scientifique par domaine et validation éditoriale.
- Publication d'un journal des versions, d'une politique de correction et d'un canal de signalement.

## 7. Fiche qualité obligatoire pour chaque contenu ou outil

Avant publication, vérifier :
- objectif et public cible définis ;
- contenu complet, structuré et compréhensible ;
- terminologie exacte et cohérente ;
- sources primaires ou institutionnelles, date et version indiquées ;
- calculs, seuils et exemples testés ;
- limites, contre-indications et avertissements utiles ;
- illustrations légendées et droits d'utilisation vérifiés ;
- affichage mobile et accessibilité contrôlés ;
- téléchargements et liens testés ;
- aucune donnée fictive présentée comme réelle ;
- date de dernière vérification et responsable éditorial identifiables.

## 8. Indicateurs de qualité et de progression

- Taux de liens internes valides.
- Taux de pages clés testées sans erreur.
- Proportion des modules dotés de cours, TD, TP, évaluations, corrigés et références.
- Proportion des outils accompagnés de tests de validation et de documentation méthodologique.
- Couverture des pays et des sources dans le Data Hub.
- Temps de chargement sur mobile et taille des ressources.
- Taux de réussite des scénarios de test des attestations.
- Nombre de contenus avec source, date et version vérifiables.
- Incidents de sécurité, erreurs signalées et délais de correction.

## 9. Règle de publication

Aucune mise à jour importante ne doit être déclarée terminée sur la seule base d'un commit GitHub. Il faut distinguer :
1. code enregistré dans le dépôt ;
2. déploiement effectué par GitHub Pages ;
3. page réellement accessible ;
4. fonction testée dans un navigateur ;
5. résultat validé sur un scénario représentatif.

**Engagement de méthode :** construire une plateforme riche, exacte et fiable, sans promettre l'absence absolue de faille. Les risques doivent être réduits, testés, documentés et corrigés continuellement.
