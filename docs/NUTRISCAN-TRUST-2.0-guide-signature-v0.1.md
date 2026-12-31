# NUTRISCAN TRUST 2.0 — Génération d'une preuve signée

**Version expérimentale :** v0.1. Ne constitue pas une certification.

## Fonctionnement
La page `nutriscan-trust-v2.html` crée ou déverrouille une clé Ed25519 locale, contrôle les deux empreintes de la preuve v1 et signe un manifeste v2. La clé privée est chiffrée dans un coffre JSON au moyen de PBKDF2-SHA-256 (310 000 itérations) et AES-256-GCM. Après déverrouillage, la clé importée dans Web Crypto est non extractible.

## Procédure
1. Ouvrir la page sur HTTPS ou localhost dans un navigateur prenant en charge Ed25519 via Web Crypto.
2. Pour une première utilisation, saisir une phrase secrète robuste (au moins 12 caractères), puis générer une clé. Sauvegarder le coffre téléchargé et conserver la phrase secrète séparément.
3. Pour une session ultérieure, sélectionner le coffre, saisir la phrase secrète et le déverrouiller.
4. Charger le dossier `nutriscan-trust-proof-sha256.json` et le fichier source exact.
5. Signer. La page refuse de signer si les empreintes v1 du fichier source ou du journal TRACE ne correspondent pas.
6. Conserver le paquet v2 signé et transmettre séparément le fichier source.

## Vérification de confiance
Le paquet contient sa clé publique. Cela permet une vérification mathématique de la signature, mais pas de prouver que la clé appartient à l'ARSNH ou à une personne donnée. Le destinataire doit comparer l'empreinte publique SHA-256 avec une empreinte obtenue par un canal indépendant et fiable.

## Limites
- Date générée par l'ordinateur client, sans horodatage tiers.
- Pas encore de registre de clés, de révocation ou de checkpoint.
- Le coffre est sensible : sa compromission permet de signer de nouveaux manifestes.
- La signature ne garantit ni la véracité, ni la représentativité, ni la qualité scientifique des données.
- Le manifeste utilise une sérialisation JSON canonique locale versionnée (clés triées, nombres finis), pas encore une implémentation certifiée RFC 8785/JCS.
- Le support Ed25519 Web Crypto dépend du navigateur. Aucun fallback cryptographique faible n'est prévu.

## Recette manuelle
Tester création et déverrouillage du coffre, phrase secrète erronée, fichier source modifié, journal TRACE altéré, signature réussie, et vérification dans un navigateur indépendant. Ne publier aucune clé privée ni phrase secrète.
