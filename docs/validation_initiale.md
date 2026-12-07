# Validation initiale — 2026-12-07

## Contrôles documentaires effectués
- Appels communautaires : 20 cellules annuelles (19 valeurs et une manquante). En 2025, la somme des cinq catégories est 4 430, égale au total publié sur la page Sécurité publique. La cellule campements 2022 est vide à la source : NA, jamais zéro. Les déchets sont mesurés en kg, pas en appels.
- Dénombrement 2024 : 518 selon HDC et 507 selon la Ville (écart 11). Les deux chiffres restent dans le fichier avec leur provenance. Le dénominateur du sondage (348 questionnaires) diffère de l'énumération. Les pourcentages de type de lieu totalisent 101 % (arrondis). Les pourcentages de problèmes de santé et de besoin de services ne mesurent pas la même chose. L'interaction policière n'est pas un indicateur d'infraction ni d'auteur.
- IGC : l'archive de la Ville donne 93,83 en 2024. Le Quotidien du 22 juillet 2026 donne 105,6 en 2025 et +11 % sur 2024, ce qui implique un millésime 2024 différent. Ne pas recalculer une variation à partir de versions différentes. Extraire toute la série d'une seule édition de StatCan.
- Le taux de criminalité du Quotidien exclut les délits routiers; l'IGC inclut les infractions routières et autres lois fédérales. L'IGC non violent ne correspond pas exactement aux crimes contre les biens.
- La Ville a modifié ses ressources, pratiques et outils de signalement communautaire : la comparabilité des appels doit être vérifiée auprès du producteur.
- DUC : conserver VALUE, STATUS, VECTOR, COORDINATE et les métadonnées. Ne jamais additionner catégories parentes et enfants; ne pas sommer les taux ni transformer les cellules supprimées en zéro. Documenter les changements de classification et la rupture de définition des affaires fondées/non fondées autour de 2018.

## À exécuter
Le téléchargement des archives StatCan n'a pas été possible dans l'environnement de rédaction (résolution DNS indisponible). Les scripts sont préparés mais leur exécution sur les fichiers sources n'a pas été réalisée. Le registre contient également des sources dont les exports ne sont pas encore acquis. Aucune série mensuelle HIFIS ou APRC n'est déclarée validée.

## Prochaines acquisitions
1. DUC détaillée (Codiac, services comparateurs et RMR) et IGC : télécharger, vérifier géographies, catégories, doublons, couverture et statuts, puis sélectionner les codes de crimes contre les biens.
2. APRC : inventorier les PDF mensuels et les changements de présentation, extraire par municipalité et contrôler les totaux. L'accès web à la page a échoué lors de cette session.
3. HIFIS : obtenir un export mensuel agrégé, les définitions, dates de révision et territoire couvert. Distinguer stock actif, nouveaux cas, sorties et retours.
4. SCHL : séries de loyers, logements et taux d'inoccupation; population par territoire cohérent.
5. Demander données d'appels et crimes géolocalisées agrégées, sans publier d'informations individuelles.

## Événements opérationnels GRC (ajout)
Les rapports annuels 2023–2025 publient les totaux de Codiac et les dix catégories les plus fréquentes de chaque année. Les catégories absentes du top 10 sont inconnues, jamais zéro. Les totaux comprennent des événements criminels et non criminels. La GRC signale une rupture méthodologique avec les rapports antérieurs à 2023. Les libellés harmonisés de ce fichier sont provisoires et doivent être revus avant toute comparaison. Contrôle arithmétique : chaque somme des dix catégories est inférieure au total annuel. Les événements ne sont pas des personnes uniques et les données ne doivent pas être assimilées aux affaires DUC.
