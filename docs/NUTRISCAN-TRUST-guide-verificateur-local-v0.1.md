# NUTRISCAN TRUST — Guide du vérificateur local v0.1

**Statut :** outil expérimental de vérification d'intégrité pour les dossiers nutriscan.trust-proof.v1.

## Objectif
Le vérificateur permet à un destinataire de recalculer indépendamment deux empreintes SHA-256 : le fichier source original à partir de ses octets exacts, et le journal TRACE à partir de sa représentation JSON compacte (JSON.stringify(trace)), conformément à la génération de la preuve v1.

## Procédure
1. Ouvrir nutriscan-trust-verifier.html dans un navigateur récent via HTTPS ou localhost (Web Crypto est requis).
2. Sélectionner le dossier nutriscan-trust-proof-sha256.json exporté par le prototype.
3. Sélectionner le fichier source original, sans le réenregistrer ni le modifier.
4. Cliquer sur « Vérifier les empreintes ».
5. Examiner séparément le format, l'empreinte source et l'empreinte TRACE.

La limite actuelle est de 50 Mo par fichier. Les fichiers sont traités localement et ne sont pas envoyés à un serveur.

## Interprétation
- **Correspondance exacte :** le contenu sélectionné produit la même empreinte SHA-256 que celle inscrite dans la preuve.
- **Empreinte différente :** le contenu n'est pas identique au contenu associé à l'empreinte, ou sa représentation ne correspond pas.
- **Format non pris en charge :** le dossier ne respecte pas le schéma v1 attendu.

Pour le journal TRACE, l'outil parse le JSON du dossier puis calcule SHA-256 sur JSON.stringify(trace). L'ordre des propriétés JSON doit donc être conservé. Ne reformatez pas le journal en le reconstruisant manuellement.

## Limites de sécurité
Ce vérificateur ne vérifie pas la signature d'un auteur ou son identité, l'origine authentique du fichier source, la véracité ou l'exhaustivité des données, la date réelle de collecte, ni l'absence de modification avant le calcul initial. Une personne qui peut remplacer le contenu et recalculer les empreintes peut produire un nouveau dossier cohérent. La version v1 ne comporte ni signature Ed25519, ni gestion de clés, ni horodatage tiers, ni registre de confiance. Une correspondance d'empreintes n'est donc ni une certification, ni une validation scientifique, ni une preuve d'origine.

## Protection des données
Le dossier TRACE peut contenir des métadonnées et des valeurs brutes sélectionnées. Dé-identifiez et minimisez les données avant tout partage. Le vérificateur n'enregistre aucun fichier et n'effectue aucune requête réseau.

## Recette manuelle à effectuer
- [ ] Vérifier une preuve valide avec son fichier source original : deux correspondances.
- [ ] Sélectionner un autre fichier source : empreinte source différente.
- [ ] Modifier une valeur dans le journal TRACE : empreinte TRACE différente.
- [ ] Charger un JSON invalide ou un schéma inconnu : rejet explicite.
- [ ] Tester un navigateur sans Web Crypto : message d'erreur, sans résultat positif.
- [ ] Tester la limite de taille et vérifier l'absence de trafic réseau.

Les contrôles statiques CI ne remplacent pas ces essais dans un navigateur réel.
