# ARSNH — Guide opérationnel de démarrage du pipeline de revue

**Version :** 1.0 — 29 décembre 2026  
**Portée :** revue systématique sur microbiome, alimentation, expositions entériques, saisonnalité et croissance linéaire chez l'enfant en Afrique subsaharienne.

## 1. Architecture documentaire

| Fichier | Unité d'enregistrement | Utilisation |
|---|---|---|
| `ARSNH-journal-recherche-bibliographique.csv` | Une recherche exécutée dans une base/plateforme | Reproductibilité des équations et dates |
| `ARSNH-grille-selection-titres-resumes.csv` | Un rapport bibliographique | Sélection indépendante par deux évaluateurs |
| `ARSNH-journal-dedoublonnage-arbitrage.csv` | Un enregistrement / groupe de doublons | Décision de fusion et traçabilité |
| `ARSNH-registre-cohortes-parentes.csv` | Une cohorte ou étude parente | Identifier les publications et participants qui se chevauchent |
| `ARSNH-grille-extraction-etudes-microbiome-croissance.csv` | Un rapport inclus | Caractéristiques générales du rapport |
| `ARSNH-resultats-estimations-microbiome-croissance.csv` | Une estimation statistique | Résultats par outcome, exposition, temps et modèle |
| `ARSNH-guide-extraction-resultats-v1.0.md` | Règles d'extraction | Standardiser les décisions |
| `ARSNH-procedure-selection-et-arbitrage-v1.0.md` | Procédure de sélection | Décisions, conflits et arbitrage |

Ne pas confondre un rapport, une étude et une cohorte parente. Plusieurs rapports peuvent provenir d'une même cohorte ; un rapport peut présenter plusieurs analyses et estimations.

## 2. Séquence obligatoire

1. Finaliser et dater le protocole et la stratégie de recherche avant la recherche exhaustive.
2. Enregistrer chaque requête exacte dans le journal de recherche, y compris la base, l'interface, les filtres, la date et le nombre de résultats exportés.
3. Exporter les résultats bruts et conserver les fichiers originaux en lecture seule.
4. Normaliser DOI et PMID ; dédoublonner automatiquement si un outil validé est disponible, puis vérifier manuellement les quasi-doublons.
5. Attribuer un identifiant permanent à chaque rapport.
6. Faire la sélection titres/résumés indépendamment par deux évaluateurs.
7. Arbitrer les divergences sans écraser les décisions initiales.
8. Récupérer les textes intégraux et documenter chaque tentative.
9. Appliquer les motifs d'exclusion au texte intégral, un motif principal par rapport et les raisons propres à chaque ensemble A/B/C lorsque nécessaire.
10. Relier les rapports aux cohortes parentes.
11. Extraire les caractéristiques des rapports et les estimations statistiques, idéalement en double pour les variables critiques.
12. Évaluer le risque de biais avec un outil adapté au dessin et à la question.
13. Réaliser la synthèse par ensemble de preuve, outcome et temporalité ; ne pas fusionner A/B/C.
14. Vérifier les nombres PRISMA à partir des journaux et registres avant de produire le diagramme final.

## 3. Identifiants et intégrité

- `REC` : référence/rapport (ex. REC0001).
- `STU` : étude (ex. STU0001).
- `COH` : cohorte parente (ex. COH0001).
- `RES` : estimation (ex. RES0001).
- Ne jamais réutiliser un identifiant supprimé.
- Ne jamais écraser un fichier d'export brut ; travailler sur une copie versionnée.
- Conserver les décisions de chaque évaluateur, la date, le motif et l'arbitre.
- Ne jamais créer une estimation ou un résultat à partir d'un résumé si les chiffres ne sont pas rapportés.

## 4. Contrôles avant sélection

- Tester la grille sur un petit lot pilote commun.
- Discuter les désaccords de compréhension et clarifier le manuel avant le lancement complet.
- Ne pas modifier les critères après examen des résultats sans dater et justifier un amendement au protocole.
- Les cas incertains au titre/résumé passent à l'étape texte intégral.
- Les protocoles sans résultats restent dans le registre des protocoles, pas dans les études de résultats.

## 5. Contrôles avant extraction

- Vérifier que le texte intégral correspond au DOI/PMID/titre.
- Vérifier effectif et dénominateur pour chaque estimation.
- Noter la page, le tableau, la figure ou le supplément.
- Distinguer LAZ/HAZ continu, variation, vitesse de croissance et retard de croissance binaire.
- Distinguer abondance taxonomique, fonctions prédites, potentiel fonctionnel métagénomique, expression et métabolites mesurés.
- Identifier les mêmes participants publiés plusieurs fois.
- Conserver NR, NA, unclear et cellules non encore extraites comme états distincts.

## 6. Construction du diagramme PRISMA

Les nombres doivent être calculés à partir des exports et décisions réels. Ne pas saisir des nombres estimés ou reconstitués de mémoire.

Documenter au minimum :
- références identifiées par base et autres méthodes ;
- doublons et autres retraits avant sélection ;
- références examinées au titre/résumé ;
- références exclues à cette étape ;
- rapports recherchés et non récupérés ;
- rapports évalués en texte intégral ;
- rapports exclus avec motifs ;
- rapports inclus ;
- études/cohortes représentées, en évitant de confondre rapports et études.

Les nombres A/B/C peuvent se chevaucher ; leur somme ne doit donc pas être forcée à égaler le total des rapports inclus.

## 7. Évaluation du risque de biais

Choisir l'outil selon le dessin et la question : par exemple RoB 2 pour essais randomisés, ROBINS-I pour interventions non randomisées, outils JBI ou NIH adaptés pour études observationnelles. Ne pas appliquer mécaniquement un outil unique à tous les dessins. Consigner la version, les domaines, les jugements, la justification textuelle et le niveau de confiance.

## 8. Conditions de publication

Avant de déclarer la revue terminée :
- stratégie de recherche actualisée et reproductible ;
- sélection en double achevée ;
- arbitrages documentés ;
- extraction vérifiée ;
- risque de biais évalué ;
- synthèse cohérente avec l'hétérogénéité ;
- diagramme PRISMA réconcilié ;
- protocole et amendements transparents ;
- données et scripts partagés dans les limites des droits, licences, consentements et règles de protection.

**Statut au 29 décembre 2026 :** architecture et modèles préparatoires. Aucun compte de sélection, résultat d'extraction ou diagramme final n'est déclaré avant l'exécution documentée du pipeline.
