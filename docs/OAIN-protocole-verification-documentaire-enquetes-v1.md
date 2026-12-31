# OAIN DATA — Protocole de vérification documentaire des enquêtes
**Version 1.0 — 31 décembre 2026**

## But
Uniformiser le repérage et la qualification des enquêtes et séries nationales dans les 54 pays africains. Ce protocole s'applique aux sources nutritionnelles, sanitaires, alimentaires et de sécurité alimentaire.

## Ordre de recherche obligatoire
1. Producteur national : institut national de statistique, ministère, agence publique ou observatoire officiel.
2. Dépôt du programme producteur : DHS, MICS, SMART ou autre dispositif d'enquête identifié.
3. Organisation internationale détentrice ou compilatrice : OMS, UNICEF, FAO, PAM, Banque mondiale, IPC, OOAS ou autre organisme compétent.
4. Rapport primaire et annexes méthodologiques.
5. Conditions d'accès et de réutilisation, vérifiées séparément du simple accès à la page.

## Preuves minimales
Une fiche ne passe au statut « Vérifiée » que si sont consignés :
- titre exact et producteur ;
- URL primaire fonctionnelle et date de consultation ;
- période de collecte et période de référence ;
- population cible et couverture géographique ;
- méthode ou plan d'échantillonnage, si publié ;
- définition de l'indicateur et unité ;
- nature de la donnée (microdonnées, résultat publié, série administrative, compilation ou estimation modélisée) ;
- statut d'accès et conditions de réutilisation ;
- citation exigée et référence de la preuve archivée.

Si un champ n'est pas publié par le producteur, inscrire « non documenté dans la source consultée » et conserver la référence. Ne pas déduire une information.

## Règles de statut
- À vérifier : aucune recherche complète consignée.
- Repérée : une ressource candidate a été trouvée, non encore authentifiée.
- Vérifiée : identité et métadonnées minimales contrôlées.
- Accès restreint : accès soumis à autorisation ou inscription.
- Droits à clarifier : licence ou conditions de réutilisation insuffisantes.
- Non disponible (confirmé) : absence établie par catalogue officiel ou confirmation écrite du producteur.
- Qualifiée : revue méthodologique et documentaire approuvée par un responsable habilité.

Les statuts « Accès restreint » et « Droits à clarifier » peuvent coexister avec « Vérifiée » dans des champs distincts ; ils ne sont pas des jugements sur la qualité statistique.

## Contrôles avant import
- Codes pays ISO3 conformes.
- Unités et dénominateurs documentés.
- Pas de conversion implicite des valeurs manquantes en zéro.
- Pas de fusion entre observations d'enquête et estimations modélisées.
- Pas de dédoublonnage qui efface des sources ou strates distinctes.
- Pas de comparaison temporelle en cas de rupture méthodologique non résolue.
- Conservation des valeurs originales, des métadonnées et de la référence.
- Import initial en brouillon / précontrôle ; validation et publication séparées.

## Revue et audit
Chaque décision doit conserver l'identifiant de la fiche, le statut précédent et nouveau, l'utilisateur responsable, l'horodatage, la justification et la référence de preuve. Une fiche ne peut être qualifiée automatiquement par simple présence d'une URL ou d'un nom d'organisme.

## Modèle de saisie
Utiliser le fichier `OAIN-fiche-inventaire-enquete-v1.csv` dans ce dossier. Une ligne correspond à une enquête ou série précisément identifiée, et non à un pays ou à un portail générique.
