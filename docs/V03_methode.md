# V03 — méthode et limites

Analyse descriptive des fichiers publics du dépôt et des extraits StatCan V02 fournis en ZIP. Les cinq premiers tableaux V03 ont été calculés directement sur les CSV GitHub (SHA des entrées : V03_provenance.csv). Les indices de gravité détaillés et les taux et classements par infraction ont été lus dans les extraits originaux 35100186_selection.csv, 35100026_selection.csv et 35100178_selection.csv, puis transcrits dans les deux CSV complémentaires. Les provenances SHA256 des archives originales figurent dans statcan_provenance.csv. 

## Contrôles exécutés
- 71 lignes de panel (7 territoires; six années manquantes pour la RMR de Fredericton), province non dupliquée.
- 11/11 années : somme des 12 catégories directes du code 200 égale au total Codiac; total identique au fichier synthétique.
- 4/4 périodes : somme des variations des catégories directes égale à la variation totale.
- 26/26 comparaisons territoriales et temporelles : décomposition population + taux égale à la variation du volume à la précision de calcul.
- Valeurs de classement : classées par accusation <= toutes les classées. Les ratios ne sont pas des probabilités de résolution de cohortes.
- Les catégories 2132, 2133, 2142 et 2143 sont imbriquées et exclues de la somme directe. Les codes 230 et 240 excluent le vol du véhicule lui-même, mais comprennent les vols DANS un véhicule. Référence officielle : https://www23.statcan.gc.ca/imdb/p3VD_f.pl?CLV=1&CPV=200&CST=01012015&CVD=246231&Function=getVDStruct&MLV=5&TVD=246228.

## Indicateurs
Population approximative P = 100 000 N / r, avec N affaires réelles et r taux DUC publié arrondi. Cette population n'est pas une série démographique indépendante. Pour deux années, la variation N2-N1 = (P2-P1)(r2+r1)/200 000 + (r2-r1)(P2+P1)/200 000. Décomposition arithmétique symétrique, non causale. Les taux détaillés approximatifs de V03_infractions_codiac.csv utilisent P; les taux publiés sont préférés lorsqu'ils figurent dans V03_classement_infractions_codiac.csv.

Contribution nette = variation de la catégorie / variation du total; négative si les directions divergent et potentiellement supérieure à 100 %. Ne pas interpréter comme une part de tous les crimes. Valeur absente si variation totale nulle ou catégorie imbriquée. 

L'agrégat exploratoire hors fraudes soustrait 2160, 2165 et 2166 du code 200. Il ne mesure pas les crimes dans l'espace public et n'est pas un indicateur officiel. L'IGC non violent n'est pas un IGC des seuls crimes contre les biens; le taux pondéré de classement non violent est distinct du ratio brut des affaires classées.

## Périmètres et périodes
Ne pas confondre Codiac, RMR policière Moncton, communauté HDC, territoire municipal et marché locatif SCHL. Le fichier V03_indicateurs_contexte.csv est une juxtaposition descriptive par année, non un panel de même territoire. Mars HDC est une fenêtre mensuelle, et les crimes une année civile. Adoption HIFIS et élargissement de la couverture en 2024. Pas de corrélation, régression ou attribution individuelle à partir de ces séries courtes et hétérogènes. Les rapports GRC comprennent des événements non criminels. Les appels municipaux dépendent de l'activité des services.

## Reproductibilité
Les fichiers V03 ont été calculés dans l'environnement de traitement (JS et Python) et enregistrés dans GitHub. Le script R 04_analyse_V03.R fournit une reproduction des calculs principaux à partir des CSV synthétiques et un contrôle des extractions originales optionnel. Il n'a pas été exécuté en R dans cet environnement. Les dates 2015, 2019, 2021 et 2024 ont été retenues comme points de référence descriptifs (long terme, avant pandémie, pic récent, variation annuelle).
