# NUTRISCAN TRACE — Spécification fonctionnelle v0.1

**Date :** 31 décembre 2026  
**Statut :** fonctionnalité expérimentale locale intégrée au prototype IFANT.  
**Schéma d'export :** `nutriscan.trace-ledger.v1`.

## 1. Finalité

NUTRISCAN TRACE documente le cheminement d'un jeu de données dans une session IFANT : import, détection du séparateur, colonnes reconnues, associations de colonnes, normalisation des observations, contrôles élémentaires, évaluation IRE et examen SVN. Le but est de faciliter la revue et la reproduction intellectuelle du traitement.

TRACE n'est pas un registre central, un système de signature, un mécanisme d'horodatage qualifié ou un stockage inviolable.

## 2. Éléments enregistrés

### 2.1 Métadonnées d'import
- nom du fichier fourni par l'utilisateur ;
- date locale d'import dans le navigateur ;
- séparateur détecté ;
- nombre de lignes et nombre d'en-têtes ;
- liste des colonnes.

### 2.2 Association et transformation
- association des champs IFANT aux colonnes d'origine ;
- numéro de ligne source ;
- valeurs brutes des champs sélectionnés (indicateur, date, valeur, territoire et source) ;
- date normalisée au format ISO lorsqu'elle est interprétable ;
- valeur numérique convertie ou null ;
- indicateurs de qualité : indicateur absent, date invalide, valeur absente/invalide, doublon potentiel.

Les valeurs nulles ne sont pas remplacées par zéro. Aucune suppression automatique de doublons n'est opérée.

### 2.3 Décisions analytiques
- évaluations IRE et dimensions retenues ;
- caractère bloquant et dimensions critiques ;
- paramètres SVN : indicateur, territoire, effectif valide, médiane, MAD, seuil, méthode et observations atypiques détectées ;
- cas indéterminés et motif ;
- référence du passeport de preuve importé, le cas échéant.

### 2.4 Journal d'événements
Chaque événement possède un numéro séquentiel dans la session, un type, une date ISO produite par le navigateur et les détails utiles. Les types initiaux sont : import CSV, association automatique, modification d'association, normalisation, évaluation IRE, évaluation SVN et export du dossier TRACE.

## 3. Structure de l'export

Le JSON contient :
- `schema` : identifiant de schéma ;
- `product`, `module`, `prototypeVersion` ;
- `createdAt` ;
- `integrity` : déclaration explicite de l'absence de signature, empreinte cryptographique et stockage append-only ;
- `import`, `sourceFile`, `headers`, `mapping` ;
- `recordCount`, `rowLineage`, `events` ;
- `analysis` : IRE, SVN et identifiant du passeport ;
- `limitations`.

Le rapport IFANT JSON inclut également le dossier TRACE complet afin de conserver le contexte de calcul avec la synthèse.

## 4. Utilisation

1. Importer un CSV dans le prototype.
2. Vérifier les associations de colonnes ; les modifier si nécessaire.
3. Lancer l'analyse et contrôler la qualité des observations.
4. Évaluer séparément l'IRE et le SVN.
5. Ouvrir la synthèse et choisir « Exporter le dossier de traçabilité » ou « Exporter le rapport JSON ».
6. Archiver ensemble, dans un espace autorisé, le fichier source, le rapport IFANT, le dossier TRACE et le passeport de preuve correspondant.

## 5. Protection des données

Le journal inclut les valeurs brutes des champs sélectionnés pour permettre le rapprochement avec les lignes sources. Il peut donc contenir des données sensibles si le CSV en contient. Avant partage :
- retirer les identifiants directs et indirects non nécessaires ;
- privilégier des données agrégées ;
- vérifier les autorisations, la licence et les règles institutionnelles ;
- ne jamais transmettre des données nominatives ou individuelles sans base légale, autorisation et mesures de protection adaptées.

Le traitement reste local dans cette version ; aucun téléversement automatique n'est implémenté.

## 6. Limites d'intégrité et de preuve

Le journal est descriptif et modifiable. L'heure provient de l'horloge du navigateur. Il ne produit :
- ni hash SHA-256 du fichier source ou du résultat ;
- ni signature électronique ;
- ni identité vérifiée de l'opérateur ;
- ni horodatage tiers ;
- ni journal serveur append-only ;
- ni preuve que le fichier importé est l'original authentique.

Par conséquent, TRACE améliore la transparence et l'auditabilité pratique, mais ne garantit pas l'intégrité cryptographique ni la non-répudiation. Une version ultérieure pourra étudier des empreintes cryptographiques, une chaîne de hachage, une signature et un registre contrôlé après analyse juridique, sécurité et gouvernance.

## 7. Critères de recette

- [ ] Un import génère un événement avec fichier, séparateur, en-têtes et effectif.
- [ ] Les associations automatiques et leurs modifications sont journalisées.
- [ ] Chaque observation garde son numéro de ligne et ses champs sources sélectionnés.
- [ ] Les valeurs manquantes et dates invalides sont explicites.
- [ ] Les doublons potentiels sont signalés sans suppression automatique.
- [ ] Les évaluations IRE et SVN sont consignées, y compris les cas indéterminés.
- [ ] Le rapport IFANT et l'export TRACE contiennent le même schéma et les éléments de provenance.
- [ ] L'export est lisible en JSON et ne déclenche aucune transmission réseau.

La présence du code et les contrôles statiques ne valent pas recette utilisateur. Les essais en navigateur et la revue de protection des données restent nécessaires.

## 8. Positionnement scientifique et propriété intellectuelle

La traçabilité de données et les journaux d'audit sont des domaines déjà connus en informatique et en gestion des données. La simple présence d'un journal ne permet donc pas de revendiquer une nouveauté ou une brevetabilité. Toute revendication devra être fondée sur une recherche d'antériorités et sur une contribution technique précisément délimitée, évaluée par un spécialiste compétent.
