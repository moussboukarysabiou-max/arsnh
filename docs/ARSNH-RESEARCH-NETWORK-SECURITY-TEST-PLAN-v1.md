# ARSNH RESEARCH NETWORK — Matrice de sécurité et de recette v1.0

**Statut :** document de contrôle préalable à l'implémentation  
**Date :** 28 décembre 2026  
**Dépendance :** résultats de l'audit Supabase en lecture seule  
**Règle :** aucune table ni politique ne doit être créée avant comparaison avec le schéma réel.

## 1. Actifs à protéger

| Actif | Sensibilité | Protection minimale |
|---|---|---|
| Identifiants de compte | Élevée | Authentification gérée par Supabase Auth |
| Email et téléphone | Élevée | Privés par défaut, jamais dans l'annuaire public |
| Profil scientifique | Modérée à élevée | Publication volontaire, champs publics sélectionnés |
| Affiliation et titres déclarés | Modérée | Libellé « déclaré », vérification séparée |
| Demandes de collaboration | Élevée | Visibles uniquement aux participants autorisés |
| Documents justificatifs | Très élevée | Stockage privé, accès temporaire contrôlé, durée de conservation définie |
| Signalements | Élevée | Accès limité à la modération |
| Journaux d'audit | Élevée | Écriture contrôlée, lecture restreinte, conservation définie |

## 2. Menaces et mesures de réduction

| Menace | Exemple | Mesure obligatoire |
|---|---|---|
| Accès horizontal non autorisé | Un membre consulte le profil privé d'un autre | RLS testée avec deux comptes distincts |
| Élévation de privilèges | Un membre s'attribue le rôle administrateur | Rôle géré côté serveur, jamais modifiable par le client |
| Fuite de coordonnées | Email exposé dans la réponse de l'annuaire | Séparer les champs privés et publics, minimiser les réponses API |
| Publication sans accord | Profil rendu public à l'inscription | Consentement explicite et horodaté |
| Usurpation d'affiliation | Faux établissement ou titre | Statut « déclaré » ; vérification manuelle documentée |
| Abus de demandes | Spam de sollicitations | Limitation de débit, blocage et signalement |
| Fuite de justificatifs | URL publique d'un document personnel | Bucket privé et URL signée à durée courte |
| Suppression incomplète | Profil supprimé mais données personnelles restantes | Procédure de suppression/anonymisation couvrant toutes les tables |
| Injection ou XSS | Contenu de biographie malveillant | Échappement en sortie, validation, pas de HTML arbitraire |
| Abus d'un compte modérateur | Consultation injustifiée des dossiers | Moindre privilège, journal d'audit, revue périodique |

## 3. Matrice minimale des autorisations

Légende : **Oui** = autorisé selon les règles métier ; **Conditionnel** = uniquement pour les ressources explicitement publiques ou assignées ; **Non** = interdit.

| Ressource | Visiteur | Membre propriétaire | Autre membre | Modérateur | Admin |
|---|---:|---:|---:|---:|---:|
| Profil public consenti | Conditionnel | Oui | Conditionnel | Conditionnel | Oui |
| Profil privé | Non | Oui | Non | Non par défaut | Accès exceptionnel journalisé |
| Coordonnées privées | Non | Oui | Non | Non par défaut | Accès exceptionnel journalisé |
| Demande de collaboration | Non | Oui | Oui si participant | Non par défaut | Accès exceptionnel journalisé |
| Dossier de signalement | Non | Non | Non | Oui si assigné | Oui |
| Paramètres de rôle | Non | Non | Non | Non | Oui, côté serveur |
| Journal d'audit | Non | Non | Non | Selon mandat | Oui |

Un rôle d'administrateur ne doit pas devenir une permission générale de consulter les données privées sans justification. Les accès exceptionnels doivent être traçables.

## 4. Scénarios de tests RLS obligatoires

Créer au minimum deux comptes de test indépendants (A et B), un compte modérateur (M) et un administrateur (D). Utiliser des données fictives.

### Profils
- A lit et modifie son propre profil : succès.
- A tente de modifier le profil de B : refus.
- Visiteur lit un profil public avec consentement actif : succès limité aux champs publics.
- Visiteur lit un profil privé : zéro ligne.
- Visiteur tente d'accéder aux colonnes privées : aucune donnée privée exposée.
- Retrait du consentement par B : le profil disparaît immédiatement des lectures publiques.

### Collaborations
- A crée une demande adressée à B : succès.
- A et B lisent la demande dont ils sont participants : succès.
- Un troisième membre tente de lire cette demande : refus.
- B accepte ou refuse la demande : seul le destinataire autorisé peut effectuer l'action.
- Une demande clôturée ne peut être réactivée par un utilisateur non autorisé.

### Groupes
- Un membre non inscrit tente de lire l'espace privé du groupe : refus.
- Un membre autorisé consulte les ressources de son groupe : succès.
- Un membre ordinaire tente d'ajouter un administrateur ou de changer le responsable : refus.
- Un responsable ne peut gérer que les groupes qui lui sont attribués.

### Modération et rôles
- Un membre soumet un signalement : succès.
- Un membre lit les signalements d'autrui : refus.
- Un modérateur traite un signalement assigné : succès et journalisation.
- Un membre modifie son propre rôle en SQL/API : refus.
- Un modérateur s'attribue le rôle administrateur : refus.
- Un changement de rôle autorisé est journalisé avec auteur, cible, date et motif.

### Suppression
- Le propriétaire demande la suppression de son compte.
- Les données liées sont supprimées ou anonymisées conformément à la politique de conservation.
- Les références nécessaires à l'intégrité ne laissent pas fuiter d'informations identifiantes.
- La révocation d'accès est effective sans délai indu.

## 5. Consentement à la publication — texte proposé

**Publication volontaire du profil scientifique**

« Je demande la publication des seuls champs que j'ai explicitement marqués comme publics dans mon profil ARSNH Research Network. Je comprends que ces informations pourront être consultées par les visiteurs du réseau. Mes coordonnées privées et mes documents justificatifs ne seront pas affichés dans l'annuaire. Je peux modifier mes choix de visibilité ou retirer mon consentement depuis mon espace membre. Les informations relatives à mes titres, affiliations et expériences restent déclaratives, sauf mention distincte d'une vérification effectuée selon une procédure documentée. »

Le consentement doit être une action distincte, non précochée, datée et versionnée. Le texte final devra être adapté à la politique de confidentialité et au droit applicable.

## 6. Conditions de mise en production

Ne pas ouvrir l'annuaire public tant que tous les points suivants ne sont pas validés :

- [ ] Schéma Supabase existant inventorié.
- [ ] Tables existantes et relations cartographiées.
- [ ] RLS activée sur toutes les tables exposées.
- [ ] Politiques testées avec comptes A, B, M et D.
- [ ] Secrets absents du dépôt et du navigateur.
- [ ] Coordonnées et justificatifs privés.
- [ ] Consentement explicite, révocable et versionné.
- [ ] Suppression/anonymisation testée.
- [ ] Limitation de débit et mécanisme de signalement actifs.
- [ ] Journalisation des actions sensibles.
- [ ] Tests mobiles, accessibilité et régression réussis.
- [ ] Sauvegarde et procédure de retour arrière documentées.

## 7. Décision technique

La conception doit privilégier la séparation des données publiques et privées plutôt qu'une seule table de profils contenant tous les champs et reposant sur des masquages côté interface. Les règles RLS doivent rester l'autorité finale. Les contrôles JavaScript sont uniquement ergonomiques et ne constituent jamais une mesure de sécurité.

**Décision :** autoriser la phase d'audit et de conception ; interdire l'ouverture publique et toute migration non revue jusqu'à validation de la matrice ci-dessus.
