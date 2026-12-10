# Moncton — criminalité, itinérance et sécurité publique

Projet de recherche indépendant. Objet : documenter l'évolution des crimes contre les biens, de l'itinérance, des interventions publiques et des conditions de sécurité à Moncton.

## Organisation
- `data/public/` : transcriptions de données publiques, avec identifiant de source.
- `data/raw/` : archives téléchargées localement (non versionnées).
- `data/processed/` : extraits générés (non versionnés).
- `scripts/` : acquisition et contrôles reproductibles.
- `docs/` : registre des sources et décisions méthodologiques.
- `qa/` : résultats des contrôles locaux (non versionnés).

Période de travail initiale : 2015–2025, avec historique DUC complet disponible depuis 1998 et 2026 traité séparément (année incomplète).

## Exécution
Depuis la racine, avec R installé :
```r
install.packages("data.table")
source("scripts/01_acquisition_statcan.R")
source("scripts/02_validation_public.R")
```
Les scripts d'acquisition nécessitent une connexion internet. Les six archives ont été fournies et traitées en V02; consulter le statut le plus récent ci-dessous.

## Périmètres
Conserver séparément la municipalité de Moncton, la zone policière de Codiac (Moncton, Dieppe et Riverview), la RMR policière et la communauté de dénombrement de l'itinérance. Comparateurs initiaux : Saint John et Fredericton. Ne pas joindre les séries comme si ces territoires étaient identiques.

Aucune donnée nominative, microdonnée policière confidentielle, localisation précise de personnes vulnérables ou information non publique ne doit être déposée dans ce dépôt public. Les données publiques ne démontrent pas que les personnes en situation d'itinérance commettent les crimes observés. Les appels de service ne sont pas des personnes ni des affaires criminelles uniques.

Voir [registre des sources](docs/sources.csv) et [journal de validation](docs/validation_initiale.md).

## Mise à jour V01 (7 décembre 2026)
Périmètre : [données publiques uniquement](docs/perimetre_projet.md). Les séries CHR, PiT et l'archive des crimes contre les biens sont disponibles. Les résultats descriptifs calculés sont dans `results/variations_descriptives_v01.csv`. Le calcul a été exécuté sur les CSV GitHub ; le script R équivalent n'a pas été exécuté ici. Pour reproduire les résultats publics sans téléchargement StatCan, lancer `source("scripts/02_validation_public.R")` puis `source("scripts/03_traitement_descriptif.R")`. Les archives StatCan étaient encore à importer à ce stade; elles ont depuis été traitées en V02. Les tables logement 34-10-0133-01 et 34-10-0127-01 sont identifiées ; attention aux différences de périmètre et de parc locatif.

## V02 — archives StatCan traitées (7 décembre 2026)
Les six archives ont été fournies et traitées : 940 814 lignes dans les extraits complets. Les séries de travail synthétiques validées sont `data/public/statcan_criminalite_2015_2025.csv`, `data/public/statcan_codiac_biens_detail_2015_2025.csv` et `data/public/statcan_logement_2015_2025.csv`. Utiliser ces fichiers en priorité plutôt que les anciennes transcriptions municipales. Documentation : `docs/statcan_validation_v02.md`, `docs/statcan_QA_extraction.csv`, `docs/statcan_provenance.csv`. Les extraits complets et métadonnées ont été fournis dans une archive distincte, hors GitHub. Les séries mensuelles APRC et HIFIS restent à compléter si elles sont publiquement accessibles.

## V03 — analyses approfondies
Voir [le portrait préliminaire](rapport/portrait_preliminaire_V03.md), [la méthode](docs/V03_methode.md) et les tableaux `results/V03_*.csv`. Les cinq tableaux analytiques ont été calculés et contrôlés; la gravité non violente et les classements par infraction ont été extraits des fichiers V02. Reproduction R : `source("scripts/04_analyse_V03.R")` (script non exécuté en R dans l'environnement actuel). Pour vérifier les chiffres publiés de gravité et classement sur les extraits originaux, définir `MONCTON_EXTRACT_DIR` avant l'exécution. Les résultats sont descriptifs et portent sur des périmètres différents.

## V04 — sécurité publique et données municipales
187 observations DUC complémentaires (17 catégories), 68 comparaisons, ressources policières et inventaire de 12 rapports mensuels repérés. Voir [méthode V04](docs/V04_methode.md). Les données mensuelles chiffrées demeurent non acquises; les comptes rendus de Riverview confirment seulement leur existence. Le contrôle Python `scripts/05_securite_V04.py` permet de vérifier les valeurs publiées contre l'extrait V02; l'extraction et les contrôles de clés ont été exécutés en Python, mais ce script de vérification séparé n'a pas été exécuté ici.

## V05 — santé et perceptions
12 indicateurs urgences, 20 trimestres naloxone (province), 5 indicateurs historiques de sécurité, 8 lignes municipales provisoires de décembre 2024. Voir `data/public/V05_*.csv`, [sources V05](docs/V05_sources.csv) et [méthode V05](docs/V05_methode.md). Les données sanitaires provinciales ne sont pas des données de Moncton. Aucun sondage récent représentatif des résidents ni série mensuelle municipale complète acquis. Le noyau annuel suffit pour rédiger le rapport; les compléments ne doivent pas bloquer la rédaction.

## V06 — première rédaction intégrée
[Rapport V06](rapport/rapport_V06.md) : neuf sections, 11 figures SVG reproductibles et revue ciblée. Générateur : `node scripts/06_figures_V06.cjs` (Node.js >= 18). Les figures ont été calculées directement dans l'environnement JavaScript à partir des fichiers GitHub, mais leur rendu graphique complet et l'exécution locale Node restent à contrôler. Le rapport est un document de travail avant diffusion; il n'est pas une publication institutionnelle. Les données mensuelles municipales incomplètes ne bloquent pas la rédaction.

## V07 — révision critique
Version de travail privilégiée : [rapport V07](rapport/rapport_V07.md). [Audit critique](docs/V07_audit_critique.md), décomposition du classement (`results/V07_decomposition_classement.csv` et détail), 12 figures. Reproduction : `python scripts/07_decomposition_classement.py` (option : chemin de l'extrait original), puis `node scripts/06_figures_V06.cjs` et `node scripts/07_figures_V07.cjs`. Le rendu Word/PDF et la relecture finale restent à effectuer. Aucune nouvelle collecte nécessaire au noyau du rapport.

## V08 — diagnostic et propositions de collaboration (8 décembre 2026)
Version de travail privilégiée : [rapport V08](rapport/rapport_V08.md). Le diagnostic V07 et ses 12 figures sont conservés sans modification. Six recommandations fondées sur les résultats, cinq projets d'analyse envisagés et [matrice de 12 besoins de données](docs/V08_matrice_donnees.csv). [Note de proposition de collaboration](rapport/proposition_collaboration_V08.md) destinée aux partenaires pressentis. Les annonces locales de 2026 ont été vérifiées dans les communications officielles disponibles; aucun accord, financement, accès non public ni évaluation causale n'est acquis. La V08 existe en Markdown/CSV; les versions Word et PDF de V07 restent distinctes.

## Chantier B01 — logement et itinérance (8 décembre 2026)
[Note exploratoire B01](rapport/B01_logement_itinerance.md), [sources](docs/B01_sources.csv), données `data/public/B01_*` et résultats `results/B01_*`. Transcriptions du rapport municipal et PiT vérifiées sur images, agrégations calculées. Écart de 5 ménages dans le tableau municipal conservé; capacité des refuges municipale et CHR 2025–26 non acquis. Aucun changement au rapport V08.

## Chantier E01 — offre de services (9 décembre 2026)
[Note E01](rapport/E01_offre_services.md) : 37 prestations, 16 organismes, 16 mesures documentées, [matrice de concordance](docs/E01_concordance_besoins.csv). Inventaire initial non exhaustif; pas de capacité totale ni de couverture calculée. Rapport V08 inchangé.

## Chantier E02 — activité des organismes (10 décembre 2026)
[Note E02](rapport/E02_activite_reseau.md), 36 observations d'activité, 23 valeurs provinciales 211 provisoires, 14 sources et contrôle des incohérences. Rapport V08 et inventaire E01 conservés. Rapports Harvest House/YMCA et sécurité alimentaire non extraits; aucun accès non public.
