# ARSNH — Durcissement du journal d'audit v3

Cette migration complète les migrations initiale et corrective du gestionnaire de revues.

- Une seule adjudication est autorisée par référence et étape.
- Le journal d'audit n'enregistre plus les lignes complètes : abstracts, URI de texte intégral et justifications sont exclus.
- Les métadonnées conservées sont limitées à l'opération, la table, l'identifiant, les statuts et les décisions.

**Non déployée.** Avant exécution, vérifier l'absence d'arbitrages déjà dupliqués, puis tester la migration dans un environnement de préproduction.
