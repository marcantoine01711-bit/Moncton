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
Les scripts d'acquisition nécessitent une connexion internet. Les extraits ne sont pas encore téléchargés ni validés sur leur contenu intégral au 7 décembre 2026.

## Périmètres
Conserver séparément la municipalité de Moncton, la zone policière de Codiac (Moncton, Dieppe et Riverview), la RMR policière et la communauté de dénombrement de l'itinérance. Comparateurs initiaux : Saint John et Fredericton. Ne pas joindre les séries comme si ces territoires étaient identiques.

Aucune donnée nominative, microdonnée policière confidentielle, localisation précise de personnes vulnérables ou information non publique ne doit être déposée dans ce dépôt public. Les données publiques ne démontrent pas que les personnes en situation d'itinérance commettent les crimes observés. Les appels de service ne sont pas des personnes ni des affaires criminelles uniques.

Voir [registre des sources](docs/sources.csv) et [journal de validation](docs/validation_initiale.md).
