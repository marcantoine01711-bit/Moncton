# Contrôles des transcriptions publiques, indépendamment du téléchargement.
if (!requireNamespace("data.table", quietly = TRUE)) stop("Installer data.table.")
library(data.table)
stopifnot(file.exists("docs/sources.csv"))
sources <- fread("docs/sources.csv", encoding = "UTF-8")
a <- fread("data/public/appels_communautaires.csv")
p <- fread("data/public/pit_2024.csv")
r <- fread("data/public/criminalite_rmr_2025.csv")
h <- fread("data/public/igc_moncton_archive_ville.csv")
stopifnot(!anyDuplicated(sources$source_id))
for (d in list(a, p, r, h)) {
  stopifnot(all(d$source_id %in% sources$source_id))
}
stopifnot(!anyDuplicated(a[, .(annee, territoire, indicateur, source_id)]))
stopifnot(!anyDuplicated(p[, .(date, territoire, indicateur, source_id)]))
stopifnot(!anyDuplicated(r[, .(annee, territoire, type_territoire)]))
stopifnot(!anyDuplicated(h[, .(annee, territoire, type_territoire)]))
categories <- c("enjeux_sociaux", "campements", "seringues", "paniers", "nettoyage")
b <- a[indicateur %in% categories]
stopifnot(nrow(b) == 20L, sum(is.na(b$valeur)) == 1L)
stopifnot(is.na(b[annee == 2022 & indicateur == "campements", valeur]))
stopifnot(all(a$valeur[!is.na(a$valeur)] >= 0))
total <- sum(b[annee == 2025, valeur])
reference <- a[annee == 2025 & indicateur == "total_appels_communautaires", valeur]
stopifnot(length(reference) == 1L, total == reference)
stopifnot(all(p[unite == "pourcent", valeur] >= 0 & p[unite == "pourcent", valeur] <= 100))
pit_hdc <- p[indicateur == "personnes_recensees" & source_id == "HDC_PIT24", valeur]
pit_ville <- p[indicateur == "personnes_recensees" & source_id == "VILLE_SOC", valeur]
stopifnot(length(pit_hdc) == 1L, length(pit_ville) == 1L)
loc <- c("refuge", "sans_abri_espace_public", "campement", "chez_autrui", "hebergement_transition", "lieu_incertain")
somme_pct <- sum(p[indicateur %in% loc & source_id == "HDC_PIT24", valeur])
stopifnot(abs(somme_pct - 100) <= 3)
stopifnot(identical(sort(h$annee), 2015:2024))
ancien <- h[annee == 2024, igc]
nouveau <- r[territoire == "Moncton", igc]
variation_publiee <- r[territoire == "Moncton", variation_igc_pct]
variation_mixte <- 100 * (nouveau / ancien - 1)
qa <- data.table(
  controle = c("cles_et_sources", "campements_2022_NA", "total_appels_2025", "ecart_PIT_2024", "somme_pct_lieux_PIT", "variation_IGC_millesimes_mixtes"),
  observe = c("OK", "NA", as.character(total), as.character(pit_hdc - pit_ville), as.character(somme_pct), sprintf("%.2f", variation_mixte)),
  attendu = c("OK", "NA", as.character(reference), "ecart_a_clarifier", "100 environ", as.character(variation_publiee)),
  statut = c("OK", "OK", "OK", "A_CLARIFIER", "OK_ARRONDI", "NE_PAS_FUSIONNER")
)
dir.create("qa", showWarnings = FALSE)
fwrite(qa, "qa/validation_public.csv")
print(qa)
