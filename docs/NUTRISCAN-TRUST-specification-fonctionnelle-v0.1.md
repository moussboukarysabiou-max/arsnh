# NUTRISCAN TRUST — Spécification fonctionnelle v0.1

**Date :** 31 décembre 2026  
**Statut :** première implémentation expérimentale dans le prototype local.  
**Schéma :** `nutriscan.trust-proof.v1`.

## 1. Objectif

TRUST ajoute des empreintes SHA-256 au dossier TRACE pour faciliter la comparaison ultérieure de contenus et détecter les modifications accidentelles ou intentionnelles du contenu haché.

## 2. Fonctionnement implémenté

À la demande de l'utilisateur, le navigateur :
1. lit les octets exacts du fichier sélectionné (ou génère les octets UTF-8 de l'exemple intégré) ;
2. construit le dossier TRACE de la session ;
3. calcule une empreinte SHA-256 des octets du fichier source ;
4. calcule une empreinte SHA-256 du JSON TRACE exact ;
5. exporte un fichier JSON regroupant la preuve et le dossier TRACE.

Le calcul utilise l'API Web Crypto (`crypto.subtle.digest`) et nécessite un contexte sécurisé, normalement HTTPS ou localhost.

## 3. Portée exacte des empreintes

- `sourceFileBytes` : empreinte SHA-256 des octets exacts du fichier sélectionné et lus par le navigateur. Pour l'exemple intégré, les octets UTF-8 sont générés dans le navigateur.
- `traceLedgerUtf8` : empreinte du texte JSON TRACE tel qu'il est produit lors de l'export.

Pour vérifier l'empreinte source, recalculer SHA-256 sur les octets du fichier original. Pour l'empreinte TRACE, recalculer sur le texte JSON exact fourni dans le dossier. Un changement de formatage JSON peut changer l'empreinte TRACE même si les données logiques paraissent identiques.

## 4. Ce que TRUST ne prouve pas

Une empreinte cryptographique seule ne prouve ni :
- la véracité, l'exactitude ou l'exhaustivité des données ;
- l'identité de l'auteur ou du collecteur ;
- l'origine authentique du fichier ;
- la date réelle de collecte ou de création ;
- l'absence de modification avant le calcul ;
- la non-répudiation ou l'existence d'un dépôt inviolable.

Aucune signature numérique, clé privée, identité vérifiée, autorité d'horodatage ou chaîne de blocs n'est implémentée dans cette version. Toute personne qui peut remplacer à la fois le fichier et ses empreintes peut fabriquer un nouveau dossier cohérent.

## 5. Sécurité et protection des données

Les opérations sont réalisées localement dans le navigateur. Le dossier exporté contient également les données TRACE et peut inclure des valeurs brutes sélectionnées. Dé-identifier et minimiser les données avant partage. Ne pas déposer des données individuelles ou sensibles dans un service public sans base légale, autorisation et mesures adaptées.

## 6. Recette manuelle

- [ ] Ouvrir le prototype en HTTPS.
- [ ] Importer un CSV synthétique et lancer l'analyse.
- [ ] Générer le dossier TRACE.
- [ ] Générer la preuve SHA-256.
- [ ] Vérifier que les deux empreintes sont des chaînes hexadécimales de 64 caractères.
- [ ] Recalculer indépendamment les empreintes à partir des représentations décrites.
- [ ] Modifier une valeur dans la représentation source, recalculer et constater une empreinte différente.
- [ ] Tester un navigateur où Web Crypto est indisponible : un message d'erreur doit être affiché sans prétendre produire une preuve.
- [ ] Vérifier l'absence de requête réseau et la protection des données exportées.

Les contrôles automatisés statiques ne remplacent pas ces essais manuels.

## 7. Étapes ultérieures

Avant d'envisager une preuve opposable ou un service multi-utilisateur : définir une sérialisation canonique versionnée, signer avec des clés protégées, gérer révocation et rotation des clés, établir un horodatage fiable, conserver les preuves dans un stockage contrôlé et faire auditer la sécurité et le cadre juridique.

## 8. Propriété intellectuelle

SHA-256, les empreintes de fichiers et les journaux de preuve sont des techniques connues. Leur intégration ne suffit pas à établir une invention brevetable. Une éventuelle contribution technique spécifique doit être isolée, comparée aux antériorités et évaluée par un conseil en propriété industrielle.
