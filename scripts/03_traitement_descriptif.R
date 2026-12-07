# Analyse descriptive des CSV publics. Exécuter depuis la racine.
library(data.table)
read <- function(n) fread(file.path("data/public", paste0(n, ".csv")), na.strings = "")
h <- read("itinerance_chr_2024_25")
a <- read("appels_communautaires")
g <- read("evenements_codiac_2023_2025")
b <- read("crimes_biens_rmr_archive_2016_2022")
p <- read("pit_2025_comparateurs")
src <- fread("docs/sources.csv")
stopifnot(!anyDuplicated(src$source_id), nrow(h)==44L, sum(is.na(h$valeur))==2L)
for (x in list(h,a,g,b,p)) stopifnot(all(x$source_id %in% src$source_id))
stopifnot(!anyDuplicated(h[,.(territoire,frequence,debut,indicateur)]))
w <- dcast(h, territoire+frequence+debut~indicateur, value.var="valeur")
stopifnot(all(w$itinerance_chronique <= w$itinerance_total, na.rm=TRUE))
stopifnot(all(p$total_calcule == p$sans_abri+p$refuges+p$transition))
res <- list()
add <- function(x,domaine,frequence,ind,debut,fin,reserve) {
  v0 <- x[period==debut & indicateur==ind,valeur]
  v1 <- x[period==fin & indicateur==ind,valeur]
  if(length(v0)!=1L || length(v1)!=1L || anyNA(c(v0,v1))) return(invisible(NULL))
  res[[length(res)+1L]] <<- data.table(domaine=domaine,frequence=frequence,indicateur=ind,
    debut=debut,fin=fin,valeur_debut=v0,valeur_fin=v1,
    variation_absolue=round(v1-v0,2),
    variation_pct=if(v0!=0)round(100*(v1/v0-1),2)else NA_real_,reserve=reserve)
}
h[,period:=as.character(debut)]
for(f in c("mars","exercice")){
  x <- h[frequence==f]
  pairs <- if(f=="mars") list(c("2020-03-01","2025-03-01"),c("2024-03-01","2025-03-01")) else
    list(c("2021-04-01","2024-04-01"),c("2023-04-01","2024-04-01"))
  for(ind in c("itinerance_total","itinerance_chronique","nouvelles_identifications","retours_itinerance"))
    for(pair in pairs) add(x,"itinerance",f,ind,pair[1],pair[2],"rupture_collecte_2024")
}
a[,period:=as.character(annee)]
for(ind in c("enjeux_sociaux","campements","seringues","paniers","nettoyage","dechets_collectes"))
  for(y in c("2023","2024")) add(a,"interventions","annee_civile",ind,y,"2025","activite_administrative")
g[,period:=as.character(annee)]
for(ind in c("total_evenements","loi_intrusion_autres","verification_bien_etre","personnes_vehicules_biens_suspects","fausses_alarmes"))
  add(g,"codiac","annee_civile",ind,"2024","2025","evenements_non_DUC")
add(g,"codiac","annee_civile","total_evenements","2023","2025","evenements_non_DUC")
b[,period:=as.character(annee)]
for(y in c("2016","2021")) add(b,"criminalite","annee_civile","crimes_contre_biens",y,"2022","archive_provisoire")
dir.create("results",showWarnings=FALSE)
resultats <- rbindlist(res)
stopifnot(nrow(resultats)==36L)
fwrite(resultats,"results/variations_descriptives_v01.csv")
print(resultats)
