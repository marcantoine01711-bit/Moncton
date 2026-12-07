# Exécuter depuis la racine du dépôt. R >= 4.1, data.table.
# Ne pas publier les extraits avant validation des géographies et classifications.
if (!requireNamespace("data.table", quietly = TRUE)) stop("Installer data.table.")
library(data.table)
stopifnot(file.exists("docs/sources.csv"))
options(timeout = max(1800, getOption("timeout")))
edition <- Sys.getenv("MONCTON_EDITION", format(Sys.Date(), "%Y-%m-%d"))
stopifnot(grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", edition))
raw <- file.path("data/raw/statcan", edition)
out <- file.path("data/processed/statcan", edition)
qa <- file.path("qa/statcan", edition)
for (p in c(raw, out, qa)) dir.create(p, recursive = TRUE, showWarnings = FALSE)
spec <- data.table(
  id = c("35100178", "35100177", "35100186", "35100026"),
  niveau = c("service", "rmr", "service", "rmr"),
  contenu = c("DUC_POL", "DUC_RMR", "IGC_POL", "IGC_RMR")
)
audit <- list()
for (i in seq_len(nrow(spec))) {
  id <- spec$id[i]
  niveau <- spec$niveau[i]
  url <- sprintf("https://www150.statcan.gc.ca/n1/tbl/csv/%s-eng.zip", id)
  archive <- file.path(raw, paste0(id, "-eng.zip"))
  if (!file.exists(archive)) {
    tmp <- paste0(archive, ".part")
    download.file(url, tmp, mode = "wb", method = "libcurl")
    invisible(unzip(tmp, list = TRUE))
    if (!file.rename(tmp, archive)) stop("Renommage impossible : ", tmp)
  }
  liste <- unzip(archive, list = TRUE)$Name
  principal <- liste[basename(liste) == paste0(id, ".csv")]
  if (length(principal) != 1L) stop("CSV principal introuvable : ", id)
  # Conserver également les métadonnées originales.
  dossier <- file.path(raw, id)
  dir.create(dossier, showWarnings = FALSE)
  unzip(archive, exdir = dossier)
  fichier <- file.path(dossier, principal)
  x <- fread(fichier, encoding = "UTF-8", na.strings = c(""), showProgress = TRUE)
  oblig <- c("REF_DATE", "GEO", "VALUE", "STATUS", "VECTOR", "COORDINATE")
  if (!all(oblig %in% names(x))) stop("Schéma inattendu : ", id, " / ", paste(setdiff(oblig, names(x)), collapse = ", "))
  # Sélection conservatrice par libellé de début. Toutes les variantes sont
  # conservées distinctement et documentées, sans agrégation automatique.
  motif <- if (niveau == "service") {
    "^(Codiac Regional|Fredericton|Saint John)(,|$)"
  } else {
    "^(Moncton|Fredericton|Saint John)(,|$)"
  }
  geos <- unique(x[, .(GEO)])
  fwrite(geos[order(GEO)], file.path(qa, paste0(id, "_geographies_disponibles.csv")))
  z <- x[grepl(motif, GEO, ignore.case = TRUE)]
  if (nrow(z) == 0L) stop("Aucune géographie sélectionnée : ", id)
  groupes <- if (niveau == "service") c("Codiac Regional", "Fredericton", "Saint John") else c("Moncton", "Fredericton", "Saint John")
  for (g in groupes) {
    if (!any(grepl(paste0("^", g, "(,|$)"), z$GEO, ignore.case = TRUE))) {
      stop("Géographie attendue non trouvée : ", g, " / ", id, ". Voir inventaire QA.")
    }
  }
  z[, REF_DATE := as.integer(REF_DATE)]
  if (anyNA(z$REF_DATE)) stop("Années invalides : ", id)
  if (anyDuplicated(z[, .(REF_DATE, VECTOR)])) stop("Doublons année × vecteur : ", id)
  if (anyDuplicated(z[, .(REF_DATE, COORDINATE)])) stop("Doublons année × coordonnée : ", id)
  fwrite(z, file.path(out, paste0(id, "_selection.csv")), na = "")
  fwrite(z[, .(n = .N, n_manquant = sum(is.na(VALUE)), debut = min(REF_DATE), fin = max(REF_DATE)), by = GEO], file.path(qa, paste0(id, "_couverture.csv")))
  fwrite(z[, .N, by = .(GEO, REF_DATE, STATUS)], file.path(qa, paste0(id, "_statuts.csv")))
  if ("Violations" %in% names(z)) {
    fwrite(unique(z[, .(Violations)])[order(Violations)], file.path(qa, paste0(id, "_infractions.csv")))
  }
  if ("Statistics" %in% names(z)) {
    fwrite(unique(z[, .(Statistics)])[order(Statistics)], file.path(qa, paste0(id, "_statistiques.csv")))
  }
  audit[[i]] <- data.table(source_id = spec$contenu[i], edition_locale = edition,
    url = url, md5_archive = unname(tools::md5sum(archive)), lignes_source = nrow(x),
    lignes_selection = nrow(z), geographies = uniqueN(z$GEO),
    debut = min(z$REF_DATE), fin = max(z$REF_DATE),
    manquants = sum(is.na(z$VALUE)), validation = "structure_ok_revue_geographies_et_codes_requise")
  rm(x, z); invisible(gc())
}
fwrite(rbindlist(audit), file.path(qa, "provenance.csv"))
message("Acquisition terminée. Examiner les inventaires et la provenance : ", qa)
