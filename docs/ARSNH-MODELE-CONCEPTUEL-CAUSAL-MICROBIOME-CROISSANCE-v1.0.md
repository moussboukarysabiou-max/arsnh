# ARSNH — Modèle conceptuel causal longitudinal (DAG)

**Version :** 1.0 — 28 décembre 2026  
**Statut :** hypothèse causale de travail à discuter avec l'équipe scientifique et le biostatisticien ; non validée empiriquement.

## 1. Question causale provisoire

Chez les enfants suivis longitudinalement pendant la période de 6 à 23 mois en Afrique de l'Ouest, dans quelle mesure les variations du microbiome intestinal précèdent-elles et sont-elles associées à la croissance linéaire ultérieure, et comment ces relations varient-elles selon l'alimentation, la saison et les expositions entériques ?

Cette formulation ne présume ni causalité ni effet médiateur démontré. Elle impose une temporalité : expositions et microbiome mesurés avant l'outcome de croissance utilisé pour l'analyse.

## 2. Diagramme

Le fichier Mermaid associé est : `docs/ARSNH-DAG-CAUSAL-MICROBIOME-CROISSANCE-v1.0.mmd`.

## 3. Définition des rôles causaux

| Variable | Rôle envisagé | Précaution |
|---|---|---|
| Saison / climat | Exposition contextuelle en amont | Définir localement les saisons et les fenêtres temporelles ; ne pas utiliser le mois comme substitut automatique |
| Disponibilité alimentaire / sécurité alimentaire | Déterminant de l'alimentation de l'enfant | Mesurer prix, disponibilité et insécurité alimentaire avec instruments adaptés |
| Alimentation de l'enfant | Exposition ; peut aussi être médiateur de l'effet saisonnier | Distinguer allaitement, diversité, fréquence, quantité et qualité |
| Eau, assainissement, hygiène et animaux | Déterminants des expositions entériques | Mesurer au niveau du ménage et, si possible, de l'environnement immédiat |
| Expositions entériques / infections | Exposition et déterminant du microbiome et de l'inflammation | Distinguer détection, charge, infection symptomatique et traitement |
| Microbiome antérieur | État biologique de départ et facteur pronostique | Définir la fenêtre de prélèvement et la stabilité temporelle |
| Microbiome à t | Exposition biologique principale potentielle | Séparer taxonomie, potentiel fonctionnel, expression et métabolites |
| Inflammation / dysfonction intestinale | Médiateur potentiel | Ne pas ajuster automatiquement si l'effet total du microbiome est visé |
| Croissance antérieure | Facteur pronostique et possible cause de l'alimentation ultérieure | Inclure pour réduire la causalité inverse, selon l'estimand |
| Croissance ultérieure | Outcome principal | Préférer changement de LAZ ou vitesse de croissance avec mesures répétées et standardisées |
| Facteurs socio-économiques et maternels | Confondants potentiels en amont | Définir précisément les variables et leur temporalité |
| Accès aux soins / traitements | Déterminant de l'exposition, du microbiome et de la croissance | Documenter antibiotiques, antiparasitaires et soins ; éviter l'ajustement indiscriminé |

## 4. Estimands à séparer

Le protocole ne doit pas utiliser l'expression « effet du microbiome » sans préciser la question.

### Estimand A — Association prospective totale
Association entre un profil ou une fonction microbienne mesuré(e) à t et la croissance linéaire entre t et t+1, après ajustement sur les causes communes mesurées antérieures pertinentes, notamment croissance antérieure, âge, site, facteurs socio-économiques, alimentation antérieure, expositions entériques antérieures et traitements antérieurs.

L'ajustement doit être guidé par un DAG final. Ne pas ajuster sur l'inflammation mesurée après le microbiome si l'objectif est l'association totale incluant une éventuelle voie inflammatoire.

### Estimand B — Association médiée
Part de l'association saison/alimentation/exposition entérique → croissance qui pourrait passer par le microbiome, ou microbiome → croissance qui pourrait passer par l'inflammation. Une analyse de médiation exige une temporalité claire et des hypothèses fortes : absence de confusion non mesurée des relations exposition–médiateur, médiateur–outcome et exposition–outcome, ainsi que traitement correct des confondants médiateur–outcome affectés par l'exposition. Ne pas présenter une médiation transversale comme mécanisme causal.

### Estimand C — Modification d'effet
Variation de l'association microbiome–croissance selon la saison, l'allaitement ou les expositions entériques. Préspécifier peu d'interactions, avec justification biologique et puissance suffisante ; éviter la recherche exploratoire d'interactions multiples.

## 5. Confusion, médiation et causalité inverse

- **Confondants potentiels :** âge exact, sexe, site, contexte socio-économique, éducation maternelle, nutrition maternelle, taille à la naissance, alimentation et allaitement antérieurs, WASH, expositions entériques antérieures, antibiotiques et accès aux soins.
- **Médiateurs potentiels :** microbiome, inflammation intestinale, selon l'exposition et l'estimand considéré.
- **Modificateurs d'effet potentiels :** saison, allaitement, âge, exposition entérique ; à confirmer et limiter.
- **Causalité inverse :** un enfant qui grandit moins bien ou tombe malade peut modifier son appétit, son alimentation, ses soins et son exposition aux médicaments. Les mesures antérieures de croissance et les fenêtres temporelles sont essentielles.
- **Confusion dépendante du temps :** l'infection et les traitements peuvent être influencés par des expositions antérieures tout en affectant les expositions ultérieures et la croissance. Les modèles classiques à ajustement conventionnel peuvent être biaisés ; envisager des modèles structurels marginaux avec pondération si la structure longitudinale, les effectifs et les données le permettent.

## 6. Calendrier de mesures à discuter

Un calendrier candidat, à valider selon faisabilité et coûts :
- **T0 (entrée) :** âge exact, sexe, contexte familial, taille/poids, croissance antérieure si disponible, alimentation, allaitement, WASH, antécédents récents d'infection et de traitements.
- **Visites répétées :** alimentation et morbidité avec fenêtres de rappel standardisées ; anthropométrie répétée ; saison locale ; médicaments et soins.
- **Sous-étude biologique :** prélèvements répétés seulement si chaîne de conservation, contrôles de contamination, autorisations et budget sont validés.
- **Outcome :** croissance mesurée après l'exposition, avec date et intervalle exacts ; privilégier la vitesse de croissance ou le changement de LAZ sur une période définie.

Les visites doivent couvrir les saisons pertinentes sans imposer un calendrier irréaliste. La fréquence ne sera fixée qu'après étude de faisabilité et simulation du compromis coût/précision.

## 7. Choix de l'analyse

1. Définir un outcome principal unique, par exemple la vitesse de croissance linéaire ou le changement de LAZ sur une fenêtre préspécifiée.
2. Définir l'exposition microbienne principale avant l'analyse : ne pas tester des centaines de taxons sans plan de multiplicité.
3. Préspécifier les covariables à partir du DAG et de la temporalité, pas à partir des p-values bivariées.
4. Utiliser des modèles longitudinaux adaptés à la répétition et au regroupement par site, en vérifiant leurs hypothèses.
5. Traiter les données manquantes et pertes de suivi avec une stratégie préspécifiée ; décrire les raisons et comparer les profils de suivi.
6. Contrôler la multiplicité des analyses omiques ; distinguer analyses confirmatoires et exploratoires.
7. Effectuer des analyses de sensibilité pour antibiotiques, infections aiguës, allaitement, alimentation, qualité des échantillons et données extrêmes.
8. Si exposition et confondants varient dans le temps et que des confondants sont affectés par l'exposition antérieure, consulter un biostatisticien causal avant de choisir entre modèles mixtes, g-formule ou modèles structurels marginaux.

## 8. Limites et garde-fous

- Le DAG représente des hypothèses, pas des faits démontrés.
- Les flèches ne garantissent pas que chaque relation est mesurable ni présente dans chaque contexte.
- La saison peut être un proxy de multiples expositions ; la mesurer par plusieurs indicateurs contextualisés.
- Le microbiome est compositionnel ; l'analyse doit tenir compte de la structure des données, de la profondeur, des lots et de la contamination.
- Une association microbiome–LAZ ne prouve pas un mécanisme ; des analyses fonctionnelles et une temporalité renforcée sont nécessaires.
- Le modèle doit être adapté après revue systématique, consultation communautaire, étude pilote et avis biostatistique.
- Ne pas prétendre à une inférence causale forte si les hypothèses d'identification ne sont pas défendables.

## 9. Décisions à prendre avant le protocole de cohorte

1. Choisir le critère principal : LAZ à un temps donné, changement de LAZ ou vitesse de croissance.
2. Choisir l'exposition microbienne principale et la méthode analytique.
3. Fixer les fenêtres temporelles et la fréquence de mesure.
4. Définir la stratégie de mesure de l'alimentation, de la saison et des expositions entériques.
5. Déterminer le jeu minimal de confondants avec un DAG discuté par les co-investigateurs.
6. Vérifier la faisabilité des prélèvements, de la conservation et des analyses.
7. Faire simuler la puissance et la précision à partir d'hypothèses empiriques.

**Décision actuelle :** DAG conceptuel préparatoire. Aucun effet causal n'est établi ; aucun lancement de cohorte n'est recommandé avant la revue complète, les accords, l'éthique et le financement.
