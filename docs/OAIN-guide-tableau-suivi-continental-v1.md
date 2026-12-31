# OAIN DATA — Guide d'utilisation du tableau de suivi continental
Version 1.0 — 31 décembre 2026

## Fichier associé

`templates/OAIN-suivi-verification-54-pays-v1.csv`

Le fichier contient une ligne par pays (54 pays) et cinq domaines de repérage :
- DHS ;
- MICS ;
- SMART / enquêtes nutritionnelles ;
- sécurité alimentaire ;
- données administratives.

Les 54 lignes sont initialisées à « À vérifier ». Ce sont des états de départ, pas des résultats de recherche.

## 1. Règles de saisie

Les champs `*_status` doivent utiliser exclusivement les valeurs suivantes :
- À vérifier
- Source repérée
- Document obtenu
- Vérification partielle
- Vérifié — métadonnées
- Droits à clarifier
- Non trouvé après recherche documentée
- Bloqué

Ne pas utiliser « absent » ou « non disponible » sans preuve documentée. Le statut « Non trouvé après recherche documentée » doit être accompagné d'un journal de recherche précisant les catalogues consultés, les termes utilisés, la date, le périmètre et les éventuelles réponses des organismes producteurs.

## 2. Champs de traçabilité

- `last_review_date` : date au format ISO 8601 (AAAA-MM-JJ).
- `reviewer` : identifiant ou nom professionnel du vérificateur.
- `primary_evidence_url` : URL directe de la source primaire consultée.
- `evidence_reference` : titre exact, page, identifiant d'enquête, nom de fichier ou référence bibliographique.
- `rights_status` : « Clarifiés », « À clarifier », « Accès restreint » ou description sourcée.
- `next_action` : action concrète requise.
- `review_notes` : réserves, champs manquants et décisions.

Si plusieurs enquêtes existent dans un même pays et domaine, ne pas les fusionner dans une cellule. Créer une fiche distincte par enquête à l'aide du modèle `OAIN-fiche-inventaire-enquete-v1.csv`, puis inscrire dans le tableau pays le statut le plus prudent et une référence vers les fiches détaillées.

## 3. Critères pour « Vérifié — métadonnées »

Ce statut ne peut être utilisé que si les éléments applicables sont étayés par une source primaire :
1. titre exact et producteur ;
2. dates de collecte et période de référence ;
3. population cible et couverture ;
4. méthode ou mention explicite de son absence dans le document ;
5. indicateurs et définitions réellement publiés ;
6. URL ou référence primaire consultable ;
7. droits d'accès et de réutilisation examinés.

La vérification des métadonnées ne vaut pas validation scientifique des résultats, autorisation de redistribution ou approbation par l'organisme producteur.

## 4. Tableau de bord et indicateurs

Les indicateurs peuvent être calculés à partir du CSV :
- pays couverts par le suivi : nombre de lignes ;
- domaines documentés : nombre de cellules par statut ;
- pays ayant au moins une source vérifiée ;
- fiches en blocage ou droits à clarifier ;
- répartition par domaine.

Toujours afficher le nombre de pays et le nombre de cellules domaine-pays comme dénominateurs distincts. Avec 54 pays et cinq domaines, la matrice contient 270 cellules de suivi. Un pays peut être vérifié dans plusieurs domaines ; ne pas additionner les statuts comme s'il s'agissait de pays uniques.

Ne pas afficher de taux de disponibilité des enquêtes à partir du seul nombre de sources repérées. Un taux de vérification doit préciser sa définition et exclure les statuts « À vérifier », « Source repérée » et « Bloqué ».

## 5. Gouvernance et sécurité

- Ne pas saisir de données individuelles, noms de répondants ou identifiants personnels.
- Ne pas déposer de microdonnées sous licence restreinte dans ce tableau.
- Ne pas stocker de mot de passe, jeton ou information d'accès.
- Conserver les preuves dans un espace institutionnel autorisé et renseigner une référence stable.
- Toute modification de statut doit être datée, attribuée et justifiée.
- Faire relire les changements importants par une deuxième personne.

## 6. État initial

Le CSV comprend 54 pays et 270 cellules domaine-pays, toutes initialisées à « À vérifier ». Aucun de ces états ne constitue une conclusion sur l'existence ou l'absence d'une enquête. Le tableau est prêt pour la collecte et le suivi ; il ne remplace pas les recherches documentaires et la revue scientifique.

## Documents associés

- [Inventaire continental](../OAIN-inventaire-continental-enquetes-nationales-v1.md)
- [Plan opérationnel de vérification](../OAIN-plan-operationnel-verification-continentale-v1.md)
- [Protocole de vérification documentaire](../OAIN-protocole-verification-documentaire-enquetes-v1.md)
- [Fiche détaillée d'enquête](OAIN-fiche-inventaire-enquete-v1.csv)

---
OAIN DATA — ARSNH
