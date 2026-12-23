# ARSNH — Plan de renforcement du Centre de veille scientifique et bibliographique (CVSB)

Version 1.0 — 23 décembre 2026  
Statut : cahier des charges. Les fonctions proposées ne sont pas réputées opérationnelles avant implémentation et tests.

## 1. État des lieux

Le dépôt contient déjà quatre pages complémentaires :
- `recherche-scientifique.html` : ARSNH Search.
- `explorateur-scientifique.html` : exploration de publications et filtres.
- `bibliotheque-references.html` : références institutionnelles et recherche en ligne.
- `ressources.html` : ressources scientifiques.

Le CVSB doit fédérer ces outils sans les remplacer ni prétendre qu'une bibliothèque personnelle synchronisée existe déjà.

## 2. Mission

Aider les chercheurs, apprenants et professionnels à repérer, organiser, évaluer et valoriser la littérature scientifique en nutrition humaine, alimentation et santé publique, avec une attention particulière aux enjeux africains.

Le CVSB ne remplace pas une revue systématique rigoureuse, un comité d'éthique ou une expertise scientifique.

## 3. Modules fonctionnels

### 3.1 Portail de veille
- Actualités scientifiques classées par thème.
- Filtres par période, type documentaire, pays/région et domaine lorsque les métadonnées le permettent.
- Date de publication, source primaire et lien de consultation.
- Distinction entre article original, revue, recommandation, rapport et prépublication.
- Signalement des notices sans date ou résumé.

### 3.2 Recherche bibliographique fédérée
Sources prioritaires à connecter selon leurs interfaces documentées : PubMed/NCBI, Europe PMC, OpenAlex et Crossref. D'autres sources ouvertes pourront être ajoutées après vérification de leurs conditions d'utilisation.

Chaque résultat conserve sa provenance et renvoie à la notice d'origine. L'indexation ou le nombre de citations ne constituent pas une preuve de qualité méthodologique.

### 3.3 Dossiers thématiques
Dossiers proposés :
- Nutrition maternelle et santé reproductive.
- Alimentation du nourrisson et du jeune enfant.
- Diversité alimentaire et sécurité alimentaire.
- Malnutrition aiguë et chronique.
- Micronutriments et anémies.
- Épidémiologie nutritionnelle.
- Systèmes alimentaires et changement climatique.
- Sciences des aliments et sécurité sanitaire.
- Nutrition et maladies non transmissibles.
- Politiques et programmes de nutrition en Afrique.

Chaque dossier indique son périmètre, sa date de mise à jour, les stratégies de recherche, les références retenues et les limites de couverture.

### 3.4 Fiches de lecture critique
Champs : référence, objectif, pays, population, devis, échantillonnage, taille d'échantillon, variables, instruments, résultats rapportés par les auteurs, limites déclarées, limites relevées par le lecteur, financement/conflits d'intérêts lorsqu'ils sont disponibles, transférabilité au contexte africain et notes personnelles.

Les résultats des auteurs doivent rester distincts des commentaires du lecteur.

### 3.5 Bibliothèque personnelle
- Enregistrement de notices dans des dossiers privés.
- États de lecture : à lire, en lecture, lu, à vérifier.
- Notes, mots-clés et association à un projet.
- Détection prudente des doublons.
- Import/export RIS, BibTeX et CSV.
- Synchronisation au compte seulement après mise en place du stockage privé et validation des politiques RLS.

### 3.6 Bulletins scientifiques
- Bulletins périodiques préparés et validés par un responsable.
- Période couverte et date de recherche.
- Méthode de sélection explicite.
- Résumés factuels avec liens primaires.
- Références et limites de couverture.
- Relecture et validation humaine avant publication.

### 3.7 Formation documentaire
Modules d'initiation à la formulation d'une question, aux opérateurs booléens, aux descripteurs, aux stratégies reproductibles, à la déduplication, à la sélection, à la lecture critique et à la gestion des références. Distinguer revue narrative, revue de portée et revue systématique.

## 4. Qualité et intégrité bibliographique

Pour chaque notice, conserver lorsque disponibles : source, URL, identifiant persistant, date de publication, date de récupération, métadonnées originales et statut de vérification.

Règles impératives :
- Ne jamais inventer DOI, PMID, auteur, année, titre ou revue.
- Ne pas fabriquer de résumé absent de la source.
- Signaler les champs manquants.
- Distinguer article évalué par les pairs, prépublication, rapport et page web.
- Signaler les corrections et rétractations lorsqu'une source fiable les indique.
- Respecter les droits d'auteur et les licences ; privilégier les liens vers les éditeurs et dépôts ouverts.
- Ne pas assimiler citations, métriques ou indexation à une validation scientifique.

## 5. Gouvernance

Rôles proposés : visiteur, membre, veilleur/documentaliste, responsable scientifique et administrateur. Les rôles définitifs doivent correspondre à la table d'autorité des accès ARSNH confirmée dans Supabase.

Les bulletins publics exigent une validation humaine. Les notes personnelles restent privées par défaut. Aucun accès à un projet de recherche ne doit être accordé automatiquement par le seul fait d'être formateur.

## 6. Architecture de données indicative

À comparer au schéma Supabase existant avant toute migration :
- thèmes et stratégies de veille ;
- notices et provenance des sources ;
- bulletins et versions ;
- dossiers de lecture et associations aux notices ;
- notes privées et fiches critiques ;
- recherches enregistrées ;
- préférences d'alertes.

Ne pas créer de tables si des objets équivalents existent déjà. Toute table exposée doit avoir des politiques RLS testées. Les exports doivent respecter les mêmes permissions que l'interface.

## 7. Déduplication

Ordre de rapprochement :
1. DOI normalisé ;
2. PMID/PMCID ou identifiant propre à la source ;
3. titre, auteurs et année avec seuil prudent ;
4. validation manuelle si ambiguïté.

Ne jamais fusionner automatiquement deux notices sur la seule similarité de titre. Conserver les identifiants des différentes sources.

## 8. Alertes

Abonnement volontaire par thème et fréquence (quotidienne, hebdomadaire ou mensuelle) si l'infrastructure le permet. Prévoir désabonnement et préférences. En cas d'échec de collecte, afficher l'échec plutôt que laisser croire que la veille est à jour. Aucun envoi sans activation explicite.

## 9. Indicateurs

Indicateurs possibles avec définitions et périodes visibles : notices récupérées, notices après déduplication, répartition par source/type, date de dernière collecte réussie, bulletins validés et dossiers personnels de l'utilisateur. Ne pas transformer ces métriques en classement de qualité.

## 10. Tests d'acceptation

- Chaque résultat identifie sa source et propose un lien primaire fonctionnel.
- La panne d'une source est signalée sans masquer les autres résultats.
- Les métadonnées originales ne sont pas altérées par les filtres.
- Aucun DOI ou résumé n'est inventé.
- Les doublons ambigus ne sont pas fusionnés automatiquement.
- Les notes privées ne sont pas lisibles par un autre compte.
- Les exports conservent les champs disponibles.
- Les bulletins sont validés par une personne habilitée.
- Les pages et parcours sont utilisables sur mobile et ordinateur.

## 11. Déploiement progressif

**Lot 1 : audit fonctionnel** des quatre pages existantes : recherche, filtres, liens, erreurs réseau, navigation et cohérence.

**Lot 2 : portail unifié** qui relie les outils sans supprimer les pages actuelles.

**Lot 3 : dossiers et fiches de lecture**, d'abord en prototype puis avec stockage privé après validation de RLS.

**Lot 4 : veille thématique**, stratégies documentées et provenance.

**Lot 5 : bulletins**, rédaction, relecture, validation, publication et archivage.

**Lot 6 : alertes et intégration à l'espace chercheur**, après tests.

## 12. Décision

Le CVSB devient la porte d'entrée documentaire de l'ARSNH. Il relie ARSNH Search, l'explorateur scientifique, la bibliothèque de références et les ressources, puis l'espace chercheur. Toute fonction nouvelle doit être testée avant d'être annoncée comme opérationnelle.
