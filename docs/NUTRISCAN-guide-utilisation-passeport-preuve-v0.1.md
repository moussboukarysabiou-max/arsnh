# Guide d'utilisation — Passeport de preuve nutritionnelle
**NUTRISCAN AFRICA · Version expérimentale 0.1**

## Accès
Depuis le prototype principal, ouvrir le lien « Ouvrir le générateur de passeport de preuve », ou ouvrir directement `nutriscan-passeport-preuve.html` dans un navigateur récent.

## Procédure
1. Attribuer un identifiant interne unique au passeport.
2. Renseigner le nom, la définition exacte et l'unité de l'indicateur.
3. Identifier le producteur et le document source. Ajouter une référence vérifiable.
4. Déclarer explicitement si la donnée est observée, estimée, modélisée, administrative ou un proxy.
5. Indiquer la période observée, la date d'extraction, le territoire et la version du découpage.
6. Décrire la méthode, le dénominateur, les limites et les conditions d'utilisation.
7. Examiner séparément les six dimensions de comparabilité.
8. Documenter le nom/fonction du réviseur, la date et la décision.
9. Générer le fichier JSON et conserver le document source original séparément.
10. Faire relire le passeport par une personne compétente avant d'utiliser l'indicateur dans une analyse.

## Interprétation du statut de comparabilité
- **Comparabilité non établie :** au moins une dimension est déclarée incompatible. Ne pas comparer directement sans méthode corrective justifiée.
- **Comparabilité indéterminée :** au moins une dimension n'a pas été évaluée et aucune incompatibilité explicite n'a été déclarée.
- **Compatibilité déclarée sous réserve :** les dimensions ont été déclarées compatibles ou partiellement compatibles ; la preuve documentaire doit encore être examinée.

Ce statut est un résumé des réponses saisies, pas une validation indépendante.

## Conservation
Le JSON exporté doit être conservé avec le document source, la version du dictionnaire d'indicateurs et, si nécessaire, les autorisations. Ne pas modifier le JSON sans incrémenter la version du passeport et renseigner l'historique.

## Limites
Le formulaire est autonome et exporte localement. Il ne vérifie pas les URL/DOI, ne stocke pas de registre partagé, ne signe pas les passeports, ne chiffre pas les pièces jointes et ne calcule pas automatiquement l'IRE. N'inscrire aucune donnée personnelle ou identifiant de patient.
