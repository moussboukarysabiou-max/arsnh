# NUTRISCAN TRUST — Recette sécurité du pilote privé du registre

**Version :** 0.1 — 31 décembre 2026  
**Statut :** plan de tests, non exécuté. Le schéma SQL associé est une proposition non déployée.

## Préconditions obligatoires
- Utiliser un projet Supabase de test dédié à NUTRISCAN, pas le projet de production ARSNH ni celui d'OAIN DATA.
- Faire relire le SQL par un responsable technique et sécurité.
- Appliquer le schéma uniquement après autorisation explicite du propriétaire du projet.
- Créer deux comptes de test authentifiés et des identités administratives de test.
- Conserver la clé service_role uniquement dans un environnement serveur contrôlé ; jamais dans le navigateur.
- Ne charger aucune donnée nutritionnelle individuelle réelle.

## Contrôles structurels
Exécuter `docs/sql/NUTRISCAN-TRUST-registre-prive-verification-v0.1.sql`.
Critères :
- Le schéma `nutriscan_trust_private` n'accorde pas USAGE à `anon` ni `authenticated`.
- RLS est activé sur toutes les tables.
- Aucune politique client ne permet d'accéder au registre.
- Les privilèges serveur sont limités au rôle de service.
- Les triggers d'audit et d'immutabilité sont présents.
- Les fonctions déclencheurs sont SECURITY INVOKER et fixent un search_path vide.

## Tests négatifs d'accès
| ID | Acteur | Action | Résultat attendu |
|---|---|---|---|
| SEC-01 | anon | Lire les clés | Refus |
| SEC-02 | authenticated | Lire les preuves | Refus |
| SEC-03 | authenticated | Insérer une clé directement | Refus |
| SEC-04 | authenticated | Modifier le statut d'une clé | Refus |
| SEC-05 | authenticated | Lire les événements d'audit | Refus |
| SEC-06 | authenticated | Lire un checkpoint privé | Refus |
| SEC-07 | navigateur | Tenter d'utiliser service_role | Aucun secret présent / test bloqué |
| SEC-08 | backend sans rôle habilité | Activer ou révoquer une clé | Refus côté API |

## Tests d'intégrité et d'audit
| ID | Action | Résultat attendu |
|---|---|---|
| INT-01 | Enregistrer une clé publique Ed25519 valide via backend | Clé en attente, empreinte recalculée côté serveur |
| INT-02 | Soumettre une clé mal formée ou un autre algorithme | Rejet |
| INT-03 | Modifier une clé existante via backend | Événement d'audit créé |
| INT-04 | Modifier/supprimer un événement de clé | Trigger bloque l'opération |
| INT-05 | Modifier/supprimer un événement d'audit | Trigger bloque l'opération |
| INT-06 | Modifier/supprimer un checkpoint publié | Trigger bloque l'opération |
| INT-07 | Enregistrer une preuve avec empreinte invalide | Contrainte rejette l'enregistrement |
| INT-08 | Révoquer une clé | Événement de révocation conservé ; historique non effacé |
| INT-09 | Consulter une preuve après révocation de la clé | Intégrité cryptographique séparée du statut de confiance |
| INT-10 | Essayer de déposer un CSV individuel dans le registre | Aucun endpoint de dépôt de fichier brut ne doit exister |

## Tests métier et séparation des rôles
- Le vérificateur d'identité ne peut pas approuver seul la clé qu'il a examinée.
- Un demandeur ne peut pas activer sa propre clé.
- Toute activation, suspension, révocation ou rotation exige un motif et une trace d'approbation.
- Un utilisateur sans rôle admin ne peut pas appeler les routes administratives, même s'il modifie son `user_metadata`.
- Les autorisations sont vérifiées côté serveur avec des données de rôle administratives contrôlées par le serveur ; jamais avec `user_metadata`.
- Un événement historique corrigé est suivi d'un nouvel événement, pas modifié en place.

## Tests de résilience
- Restaurer une sauvegarde dans un environnement isolé.
- Vérifier la continuité des séquences et l'intégrité des checkpoints.
- Simuler une perte de clé de service et documenter rotation/incident.
- Vérifier les limites de taille, rate limits, validation de schéma et rejeu d'une demande.
- Tester la disponibilité et les alertes de sécurité.

## Décision de sortie
Le pilote reste fermé tant que tous les tests SEC-01 à SEC-08 et INT-01 à INT-10 ne sont pas exécutés et documentés, qu'une revue des rôles n'a pas été faite et qu'un contrôle indépendant n'a pas validé le modèle. Un test planifié n'est pas un test réussi.
