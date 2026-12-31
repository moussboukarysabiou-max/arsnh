# NUTRISCAN AFRICA — Spécification du Passeport de preuve nutritionnelle
**Version :** 0.1 — **Date :** 31 décembre 2026  
**Statut :** spécification fonctionnelle expérimentale.

## 1. Finalité
Le Passeport de preuve nutritionnelle est une fiche structurée, versionnable et exportable qui accompagne un indicateur depuis sa source jusqu'à son interprétation. Il rend visibles les métadonnées nécessaires à la traçabilité et à l'examen de comparabilité. Il ne constitue ni une certification, ni une validation automatique de la véracité de la source.

## 2. Entité centrale
Un passeport décrit un indicateur dans un contexte de production précis. Un même indicateur peut avoir plusieurs passeports si la source, la période, la population, la méthode ou le territoire changent.

Identifiant recommandé : `NUT-[ISO3]-[ANNEE]-[SEQUENCE]`. L'identifiant doit être unique dans le registre de l'organisation. Il ne doit pas contenir de donnée personnelle.

## 3. Schéma minimal
### Identité de l'indicateur
- identifiant du passeport et version ;
- nom et définition opérationnelle exacte ;
- unité ;
- population cible et désagrégations.

### Source et provenance
- producteur ;
- titre du document source ;
- URL, DOI ou cote d'archive ;
- type de source : enquête, routine administrative, surveillance, estimation modélisée, publication ou autre ;
- statut de la donnée : observée, estimée, modélisée, déclarée administrativement, proxy contextuel ou indéterminé ;
- date d'extraction/réception ;
- licence, autorisation et restrictions d'utilisation.

### Couverture et méthode
- début et fin de période ;
- territoire et référentiel géographique avec version ;
- méthode de production, plan d'échantillonnage et pondération le cas échéant ;
- numérateur et dénominateur ou formule ;
- limites documentées et ruptures de série.

### Comparabilité
État de contrôle distinct pour définition, unité, population, période, géographie et dénominateur : oui documenté, partiel, non ou non évalué. Une réponse « non » ne doit pas être masquée par un score moyen. Les règles d'agrégation doivent être explicites.

### Revue et historique
- évaluateur, fonction et date ;
- statut : à documenter, en revue, admissible sous réserve, non admissible ou bloqué ;
- justification, transformations, corrections et journal des modifications ;
- version du schéma et date de génération.

## 4. Règles d'intégrité
1. Un champ absent reste absent ; il n'est pas remplacé par une valeur supposée.
2. Une estimation modélisée reste étiquetée comme telle dans tous les exports.
3. Une source secondaire qui réutilise une source primaire n'est pas une preuve indépendante.
4. La date d'extraction ne doit pas être confondue avec la période d'observation.
5. Les limites administratives doivent référencer un découpage et sa version.
6. Une comparaison n'est pas admissible si la définition, la population, l'unité, le dénominateur ou l'échelle géographique sont incompatibles, sauf méthode de conversion/standardisation documentée et validée.
7. Un passeport ne prouve pas à lui seul l'authenticité du document : un contrôle de la pièce source est requis.
8. Chaque modification doit produire une nouvelle version ou une entrée d'historique, sans écraser silencieusement l'état antérieur.

## 5. Relation avec IFANT
Le passeport alimente la revue IRE par ses métadonnées, mais l'IRE reste une évaluation explicite selon son propre manuel de cotation. Il ne faut pas convertir automatiquement « passeport complet » en « donnée fiable ».

Le SVN doit référencer l'identifiant du passeport utilisé pour chaque série. Si des passeports indiquent des définitions, unités, populations ou géographies incompatibles, le système doit bloquer la comparaison ou exiger une justification méthodologique documentée.

Le résultat IFANT doit conserver :
- identifiant(s) de passeport ;
- version du passeport et du schéma ;
- version des règles IRE/SVN ;
- paramètres de calcul ;
- date d'exécution ;
- exclusions et avertissements ;
- décision de revue humaine.

## 6. Prototype livré
Le fichier `nutriscan-passeport-preuve.html` fournit un formulaire autonome, utilisable localement, avec :
- sections d'identification, source, période, territoire, méthode, comparabilité et revue ;
- contrôles de champs obligatoires et cohérence chronologique ;
- état descriptif de comparabilité ;
- export JSON local ;
- impression ou enregistrement PDF via le navigateur.

Le prototype ne fournit pas encore de registre multi-passeports, d'authentification, de signature électronique, de vérification automatique des DOI/URL, de stockage centralisé, de contrôle cryptographique des pièces, de synchronisation ni de liaison technique automatique avec le calcul IRE/SVN. Ces fonctions sont des évolutions et ne doivent pas être présentées comme existantes.

## 7. Schéma JSON
Le prototype utilise le schéma `nutriscan.evidence-passport.v1`. Les champs sont regroupés en `indicator`, `source`, `coverage`, `methodology`, `comparability`, `review` et `governance`. Le schéma doit être versionné ; les changements incompatibles nécessitent une nouvelle version majeure.

## 8. Tests d'acceptation requis
- Refuser la génération si les identifiants, définition, unité, producteur, titre, période, territoire ou statut de revue obligatoires manquent.
- Refuser une date de fin antérieure à la date de début.
- Préserver le statut modélisé/estimé dans le JSON.
- Garder séparées période d'observation et date d'extraction.
- Signaler chaque dimension de comparabilité « non » ou « non évalué ».
- Ne jamais afficher une certification automatique.
- Générer un JSON valide, réouvrable et conforme au schéma.
- Vérifier l'impression et l'export sur navigateurs et appareils ciblés.
- Vérifier que le formulaire ne réalise aucune requête réseau.
- Tester les caractères accentués, apostrophes, URL longues et textes contenant des symboles.
- Vérifier que le formulaire ne recueille aucune donnée personnelle non nécessaire.

## 9. Sécurité et gouvernance
Ne pas saisir de noms de patients, identifiants individuels ou données de santé personnelles. Les passeports peuvent contenir des informations contractuelles ou des liens vers des documents restreints : contrôler leur diffusion. Pour un futur registre partagé, définir rôles, journal d'accès, politique de conservation, sauvegardes, gestion des versions et procédure de correction.

## 10. Limites et prochaines évolutions
Priorités futures, après tests utilisateurs :
1. bibliothèque locale de passeports avec import/export en lot ;
2. validation JSON par schéma formel ;
3. empreinte cryptographique des fichiers sources et historique de versions ;
4. liaison explicite du passeport au jeu de données et au rapport IFANT ;
5. revue multi-évaluateurs et piste d'audit ;
6. synchronisation sécurisée facultative avec consentement et gouvernance institutionnelle.

Aucune de ces évolutions futures n'est réputée réalisée dans la version actuelle.
