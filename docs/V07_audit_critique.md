# Audit critique V07 — 7 décembre 2026

Objet : relire le rapport V06 sous les angles de la validité statistique, de la pertinence des analyses, de l'argumentation et de la présentation. Audit interne effectué par l'assistant, pas une évaluation par des relecteurs externes.

## 1. Validité et mesures

| Point | Gravité | Correction / décision |
|---|---|---|
| Modification de la définition des affaires fondées/non fondées et des catégories de classement en 2018 | Importante | Réserve ajoutée en méthodologie et rupture signalée dans les deux premiers graphiques; comparaison depuis 2019 privilégiée. Effet local non estimé. |
| Confusion possible entre Codiac, municipalité, RMR et communauté HDC | Importante | Sensibilité territoriale : en 2015–2025, taux Codiac −3,5 % et RMR +0,7 %; en 2019–2025, −20,4 % et −18,5 %. Ne pas généraliser le signe décennal. |
| Ratio de classement interprété comme une probabilité de résolution | Importante | Reformulation : affaires classées durant l'année, pouvant concerner des affaires antérieures, divisées par affaires réelles de l'année; peut excéder 100 % dans une catégorie. |
| Composition des infractions et classement | Importante | Nouvelle décomposition arithmétique symétrique des douze catégories directes, contrôlée sur 2015–2025. Pas de mesure causale de l'efficacité. |
| HIFIS | Importante | Changement de couverture clairement signalé; la référence HDC est mars 2024. +33,6 % en 2024–2025 à partir du tableau (le commentaire du HDC mentionne 35 %, approximation non reprise); chronique +64,2 %. Indicateur HDC d'itinérance cachée ou sans abri, 32 % et environ 65 %, non assimilable à la seule rue. |
| Marché locatif | Modérée | Parc des immeubles de six logements et plus; inoccupation des immeubles de financement privé. Loyers nominaux, pas d'indicateur d'abordabilité. |
| Perceptions | Importante | 2014 seulement comme référence comparable; ajout de la différence historique femmes/hommes. Aucune évolution actuelle mesurable. |
| Santé et opérations policières | Modérée | Conserver les périmètres; ne pas assimiler appels, événements et personnes. |
| Rapports municipaux mensuels incomplets | Importante pour analyse locale fine | Ne pas utiliser une observation isolée comme série. Limite maintenue. |

## 2. Nouveaux contrôles et résultats

Extrait local original 35100178_selection.csv, GEO 13709, 12 catégories directes : 132 couples année-code, 264 valeurs d'affaires réelles et classées. Python : réconciliation des deux totaux par année sur 11 années, puis décomposition symétrique sur quatre périodes. Les mêmes calculs ont été reproduits dans JavaScript au moment du transfert vers GitHub : 11/11 réconciliations et 4/4 identités.

Pour catégorie k, w = part des affaires réelles, r = ratio de classement. Variation en points = 100 × somme[(w1−w0)(r0+r1)/2 + (r1−r0)(w0+w1)/2]. La première composante reflète la composition, la seconde les ratios au sein des catégories. Le code 2178 présente zéro affaire et zéro classement aux deux extrémités des quatre périodes : contribution nulle; aucun cas de dénominateur nul à une seule extrémité. Ne pas plafonner les ratios à 100 %. En 2019–2025 : −2,0965 points = +1,1002 −3,1967; principale composante négative intracatégorie : vols de 5 000 $ ou moins et fraudes. Résultats descriptifs, sans attribution causale. Le script Python autonome de reproduction est fourni; ses calculs ont été réalisés dans Python et JavaScript, mais le fichier autonome n'a pas été exécuté depuis une copie locale complète du dépôt.

## 3. Sources scientifiques

Vérification des notices et des résultats pertinents : Sampson et Raudenbush (2004), Cotter (2021), Kouyoumdjian et al. (2019), Brooks (2025), Lamboley et al. (2025). Vérification de la définition DUC via les notes officielles et l'article Juristat 2024. Le texte et les images des pages du CHR 2024–25 relatives aux résultats mensuels et au changement de collecte ont été rouverts. Les sources consultées n'ont pas toutes fait l'objet d'une nouvelle lecture intégrale; ce n'est pas une revue systématique.

## 4. Argumentation et figures

Révision du résumé, des précautions méthodologiques, de l'interprétation du classement, de l'analyse de l'itinérance, de la discussion et des pistes de suivi. Le rapport conserve le double objectif : documenter les préoccupations en matière de sécurité et distinguer les phénomènes observés sans attribuer d'infractions au statut résidentiel.

Quatre figures adaptées pour matérialiser la rupture DUC de 2018 et HIFIS de 2024, interrompant les segments concernés. Nouvelle figure de décomposition. Les 12 liens d'images du rapport V07 ont été relus depuis GitHub et les SVG existent; les fichiers contiennent un élément SVG complet. Contrôle visuel exhaustif du rendu à l'écran et sur papier non réalisé. Le script Node de génération V07 est enregistré; la logique a été exécutée dans JavaScript, l'exécution dans Node local n'a pas été testée.

## 5. Verdict

Fond du rapport suffisamment développé pour passer à la mise en page. Reste avant publication : contrôle visuel de toutes les figures dans le document final, vérification des sauts de page et des citations, relecture éditoriale finale. Pas de nouvelle collecte prioritaire, sauf accès ultérieur à une série municipale mensuelle cohérente ou à des résultats publics récents sur les perceptions. Ne pas présenter cette version comme une expertise institutionnelle ni une validation indépendante par les pairs.
