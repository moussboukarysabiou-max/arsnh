# ARSNH NUTRI-EQUITY AFRICA — Spécification méthodologique v1.0

**Statut :** spécification de conception — ne constitue pas une fonctionnalité déployée.  
**Périmètre :** analyse descriptive et comparative des inégalités nutritionnelles entre sous-populations et territoires.

## 1. Finalité

NUTRI-EQUITY AFRICA doit aider les analystes à décrire les écarts nutritionnels, leur distribution et leur évolution, sans transformer des associations descriptives en explications causales. Le module ne doit afficher aucun chiffre prérempli présenté comme observation réelle. Toute estimation doit rester liée à sa source, sa population, sa période, sa définition et sa méthode.

## 2. Unité d'observation et métadonnées minimales

Chaque observation doit comporter, autant que possible :

- pays et code ISO3 ;
- indicateur et définition opérationnelle ;
- valeur, unité et type de mesure (prévalence, moyenne, taux, ratio, effectif) ;
- année ou période de collecte, distincte de l'année de publication ;
- population cible, tranche d'âge, sexe et dénominateur ;
- strate de désagrégation (région, résidence, richesse, niveau d'instruction, etc.) ;
- source primaire, URL/DOI ou identifiant de rapport, page/table si disponible ;
- méthode de collecte, plan de sondage et pondération ;
- statut de vérification et notes sur les limites.

Les valeurs manquantes ne doivent jamais être converties en zéro. Les catégories, unités, dénominateurs et définitions incompatibles doivent être signalés avant toute comparaison.

## 3. Mesures d'inégalité

### 3.1 Écarts simples

- Différence absolue : valeur du groupe A moins valeur du groupe B, exprimée dans l'unité de l'indicateur.
- Ratio relatif : valeur du groupe A divisée par celle du groupe B, uniquement si le dénominateur est strictement positif et les groupes sont comparables.
- Écart extrême : différence entre les groupes définis comme les plus défavorisé et favorisé, avec ordre explicite et justifié.

Le module doit afficher les valeurs de chaque groupe à côté de l'écart calculé. Il doit préciser le sens favorable/défavorable de l'indicateur : une prévalence plus élevée n'a pas la même interprétation pour la diversité alimentaire minimale et pour l'émaciation.

### 3.2 Gradient socio-économique

Le Slope Index of Inequality (SII) et le Relative Index of Inequality (RII) ne doivent être calculés que si les données permettent d'ordonner les sous-groupes selon un rang socio-économique documenté et si les effectifs/pondérations sont disponibles. La méthode de régression, la variable de rang, le codage et les incertitudes doivent être documentés. Ne pas calculer SII/RII à partir de simples étiquettes non ordonnées.

### 3.3 Indice de concentration

L'indice de concentration exige une variable de résultat, un classement socio-économique individuel ou agrégé approprié et des pondérations adaptées au plan d'enquête. Il ne doit pas être estimé à partir d'un simple tableau de pourcentages de groupes sans information suffisante. La convention de signe et la correction éventuelle pour résultats bornés doivent être indiquées.

### 3.4 Incertitude statistique

Les intervalles de confiance, erreurs-types et tests ne peuvent être produits que si les informations nécessaires sont disponibles. Pour les enquêtes en grappes/stratifiées, les calculs doivent tenir compte du plan de sondage. À défaut, le module doit afficher « incertitude non calculable avec les métadonnées fournies » et s'abstenir d'un test naïf.

## 4. Règles de comparabilité

Avant de comparer deux observations, vérifier :

1. définition et version de l'indicateur ;
2. population cible, âge et sexe ;
3. dénominateur et période de rappel ;
4. unité et méthode de mesure ;
5. représentativité géographique ;
6. plan de sondage, pondération et qualité des données ;
7. période de collecte et éventuelle rupture méthodologique.

Attribuer un statut explicite :
- **Comparable** : les critères essentiels sont compatibles et documentés ;
- **Comparable avec réserve** : comparaison informative mais une différence méthodologique importante doit être signalée ;
- **Non comparable** : définition, population ou méthode incompatible ou inconnue.

Ne jamais fusionner automatiquement les trois statuts dans un même classement.

## 5. Visualisations autorisées

- graphiques en points ou barres pour les écarts entre groupes ;
- courbes temporelles uniquement lorsque les définitions et populations restent suffisamment stables ;
- cartes seulement avec limites géographiques et couverture documentées ;
- intervalles d'incertitude lorsque disponibles ;
- affichage visible des années, unités, populations et sources.

Éviter les cartes choroplèthes si la donnée n'est disponible qu'au niveau national mais que le rendu suggère une précision infranationale.

## 6. Gouvernance des sources

Ordre de préférence à adapter au sujet : rapports nationaux d'enquêtes représentatives et instituts statistiques ; ministères et systèmes nationaux d'information sanitaire ; UNICEF, OMS, FAO, Banque mondiale et autres agences dont les métadonnées sont accessibles ; publications scientifiques évaluées par les pairs.

Les estimations modélisées doivent être distinguées des mesures d'enquête. Enregistrer l'édition, le millésime et la date de consultation des bases. Une source institutionnelle n'est pas automatiquement une source comparable ou exempte de révision.

## 7. Sécurité, confidentialité et éthique

Le module doit privilégier les données agrégées. Ne pas accepter de données nominatives ou d'identifiants directs de participants. Prévoir des seuils de suppression ou d'agrégation pour limiter le risque de ré-identification dans les petits sous-groupes. Toute publication doit être conforme aux autorisations, licences et règles nationales applicables.

## 8. Critères d'acceptation

- Aucun jeu de données fictif n'est présenté comme réel.
- Les valeurs manquantes ne sont pas traitées comme zéro.
- Chaque résultat exporté conserve source, définition, année, population et unité.
- Les comparaisons non comparables sont bloquées ou explicitement averties.
- SII/RII et indices de concentration sont indisponibles si les données requises manquent.
- Les calculs tenant compte du plan de sondage ne sont pas remplacés silencieusement par des calculs simples.
- Les exports incluent les filtres, limites et avertissements.
- Les données individuelles sensibles sont refusées ou traitées dans un environnement adapté, jamais dans un outil public non sécurisé.

## 9. Plan de réalisation

1. Import CSV et validation de schéma/métadonnées.
2. Profilage des données et rapport de qualité.
3. Comparaisons descriptives et écarts absolus/relatifs.
4. Gestion des enquêtes complexes et incertitudes.
5. SII/RII et indices de concentration après validation statistique.
6. Visualisations, exports reproductibles et journal des transformations.

**Règle de publication :** une étape ne peut être annoncée comme opérationnelle qu'après tests automatisés, vérification des calculs sur jeux de référence documentés et contrôle des exports.
