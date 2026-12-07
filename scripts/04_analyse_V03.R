# R >= 4.1; data.table. Depuis la racine du dépôt.
library(data.table)
read <- function(n) fread(file.path("data/public",paste0(n,".csv")),na.strings="",colClasses=list(character=c("geo_code","table")))
c <- read("statcan_criminalite_2015_2025")
d <- fread("data/public/statcan_codiac_biens_detail_2015_2025.csv",colClasses=list(character="code_duc"))
l <- read("statcan_logement_2015_2025")
h <- fread("data/public/itinerance_chr_2024_25.csv")
a <- fread("data/public/appels_communautaires.csv")
g <- fread("data/public/evenements_codiac_2023_2025.csv")
val <- function(x,k="valeur") {stopifnot(nrow(x)<=1);if(nrow(x)==0) NA_real_ else x[[k]][1]}
cv <- function(t,geo,m,y) val(c[table==t & geo_code==geo & metric==m & annee==y])
dv <- function(k,y) val(d[code_duc==k & annee==y],"affaires_reelles")
lv <- function(m,y) val(l[geo_code=="305" & metric==m & annee==y])
hv <- function(m,y) val(h[frequence=="mars" & indicateur==m & substr(as.character(debut),1,4)==as.character(y)])
av <- function(m,y) val(a[indicateur==m & annee==y])
gv <- function(m,y) val(g[indicateur==m & annee==y])
labels <- c("210"="Introductions par effraction","211"="Possession de biens volés","212"="Trafic de biens volés","220"="Vols de véhicules","230"="Vols de plus de 5 000 $ hors vol de véhicule","240"="Vols de 5 000 $ ou moins hors vol de véhicule","2160"="Fraude","2165"="Vol d'identité","2166"="Fraude à l'identité","250"="Méfaits","2110"="Incendies criminels","2178"="Modification du NIV","2132"="Vols de plus de 5 000 $ dans un véhicule","2133"="Vols à l'étalage de plus de 5 000 $","2142"="Vols de 5 000 $ ou moins dans un véhicule","2143"="Vols à l'étalage de 5 000 $ ou moins")
parents <- names(labels)[1:12]
groups <- data.table(table=c(rep("35100178",4),rep("35100177",3)),geo_code=c("13709","13007","13027","13","13305","13310","13320"),territoire=c("Codiac","Fredericton","Saint John","Nouveau-Brunswick","Moncton","Saint John","Fredericton"),perimetre=c(rep("service",3),"province",rep("RMR_policiere",3)))
panel <- rbindlist(lapply(seq_len(nrow(groups)),function(i) {
  q <- groups[i]; t <- q$table; geo <- q$geo_code
  rbindlist(lapply(2015:2025,function(y){
    n <- cv(t,geo,"property_count",y); if(is.na(n)) return(NULL)
    rate <- cv(t,geo,"property_rate",y); cl <- cv(t,geo,"property_cleared",y); ch <- cv(t,geo,"property_charge",y)
    stopifnot(rate>0,ch<=cl)
    cbind(q,data.table(annee=y,affaires=n,taux_100000=rate,population_reconstituee_approx=1e5*n/rate,classees=cl,classees_accusation=ch,pct_classees=100*cl/n,pct_accusation=100*ch/n,igc_global=cv(if(t=="35100178") "35100186" else "35100026",geo,"csi",y)))
  }))
}))
changes <- rbindlist(lapply(seq_len(nrow(groups)),function(i){
  q <- groups[i]; geo <- q$geo_code; z <- panel[geo_code==geo]
  rbindlist(lapply(c(2015,2019,2021,2024),function(y){
    u <- z[annee==y]; v <- z[annee==2025]; if(!nrow(u)||!nrow(v))return(NULL)
    pp <- (v$population_reconstituee_approx-u$population_reconstituee_approx)*(v$taux_100000+u$taux_100000)/2e5
    rr <- (v$taux_100000-u$taux_100000)*(v$population_reconstituee_approx+u$population_reconstituee_approx)/2e5
    stopifnot(abs(pp+rr-(v$affaires-u$affaires))<1e-6)
    data.table(territoire=q$territoire,perimetre=q$perimetre,geo_code=geo,debut=y,fin=2025,n_debut=u$affaires,n_fin=v$affaires,var_volume_pct=100*(v$affaires/u$affaires-1),taux_debut=u$taux_100000,taux_fin=v$taux_100000,var_taux_pct=100*(v$taux_100000/u$taux_100000-1),var_population_approx_pct=100*(v$population_reconstituee_approx/u$population_reconstituee_approx-1),composante_population_affaires=pp,composante_taux_affaires=rr,var_classement_pp=v$pct_classees-u$pct_classees,var_accusation_pp=v$pct_accusation-u$pct_accusation)
  }))
}))
detail <- rbindlist(lapply(2015:2025,function(y){
  n <- dv("200",y); stopifnot(sum(sapply(parents,dv,y=y))==n,n==cv("35100178","13709","property_count",y))
  P <- panel[geo_code=="13709" & annee==y,population_reconstituee_approx]
  k <- names(labels); v <- sapply(k,dv,y=y)
  data.table(code_duc=k,libelle=unname(labels),niveau=ifelse(k %in% parents,"direct","imbrique"),annee=y,affaires=unname(v),part_total_pct=100*v/n,taux_100000_approx=1e5*v/P)
}))
contr <- rbindlist(lapply(c(2015,2019,2021,2024),function(y){
  k <- names(labels); u <- sapply(k,dv,y=y); v <- sapply(k,dv,y=2025); total <- dv("200",2025)-dv("200",y)
  stopifnot(sum((v-u)[k%in%parents])==total)
  data.table(debut=y,fin=2025,code_duc=k,libelle=unname(labels),niveau=ifelse(k%in%parents,"direct","imbrique"),n_debut=u,n_fin=v,variation_n=v-u,variation_pct=ifelse(u!=0,100*(v/u-1),NA_real_),contribution_nette_pct=ifelse(k%in%parents & total!=0,100*(v-u)/total,NA_real_))
}))
context <- rbindlist(lapply(2015:2025,function(y){
  z <- panel[geo_code=="13709" & annee==y]; n <- z$affaires; nf <- n-sum(sapply(c("2160","2165","2166"),dv,y=y))
  hom <- hv("itinerance_total",y); chron <- hv("itinerance_chronique",y)
  data.table(annee=y,codiac_biens_n=n,codiac_biens_taux=z$taux_100000,codiac_biens_hors_fraudes_n=nf,codiac_biens_hors_fraudes_taux=nf*z$taux_100000/n,communaute_itinerance_mars=hom,communaute_itinerance_chronique_mars=chron,part_chronique_pct=100*chron/hom,moncton_loyer_2ch_6plus=lv("rent_2bed_6plus",y),moncton_inoccupation_6plus=lv("vacancy_6plus",y),ville_campements_appels=av("campements",y),ville_enjeux_sociaux_appels=av("enjeux_sociaux",y),codiac_evenements=gv("total_evenements",y))
}))
stopifnot(nrow(panel)==71,nrow(changes)==26,nrow(detail)==176,nrow(contr)==64,nrow(context)==11)
# Reproduction dans un répertoire distinct; ne pas écraser les résultats publiés.
out <- "qa/V03_reproduction"; dir.create(out,recursive=TRUE,showWarnings=FALSE)
tables <- list(panel_criminalite=panel,comparaisons_temporelles=changes,infractions_codiac=detail,contributions_codiac=contr,indicateurs_contexte=context)
for(n in names(tables)){
  x <- tables[[n]]
  nums <- names(x)[vapply(x,is.numeric,logical(1))]
  x[,(nums):=lapply(.SD,round,4),.SDcols=nums]
  fwrite(x,file.path(out,paste0("V03_",n,".csv")),na="")
}
# Facultatif : MONCTON_EXTRACT_DIR pointe vers les extraits V02 décompressés.
ex <- Sys.getenv("MONCTON_EXTRACT_DIR")
if(nzchar(ex)){
  x <- fread(file.path(ex,"35100178_selection.csv"))
  x <- x[grepl("\\[13709\\]$",GEO) & REF_DATE%in%c(2015,2021,2024,2025)]
  x[,code_duc:=sub("^.*\\[(\\d+)\\]$","\\1",Violations)]
  s <- fread("results/V03_classement_infractions_codiac.csv",colClasses=list(character="code_duc"))
  metrics <- c(affaires_reelles="Actual incidents",classees_accusation="Cleared by charge",taux_100000="Rate per 100,000 population",classees="Total cleared")
  for(i in seq_len(nrow(s))) for(m in names(metrics)){
    w <- x[code_duc==s$code_duc[i] & REF_DATE==s$annee[i] & Statistics==metrics[[m]],VALUE]
    stopifnot(length(w)==1,isTRUE(all.equal(w,s[[m]][i])))
  }
  cat("Classements et taux publiés vérifiés.\n")
  ig <- read("statcan_gravite_detail_2015_2025")
  met <- c(igc_non_violent="Non-violent crime severity index",igc_violent="Violent crime severity index",classement_pondere_non_violent="Non-violent weighted clearance rate")
  for(t in unique(ig$table)){
    xx <- fread(file.path(ex,paste0(t,"_selection.csv")))
    xx[,geo_code:=sub("^.*\\[(\\d+)\\]$","\\1",GEO)]
    zz <- ig[table==t]
    for(i in seq_len(nrow(zz))){
      w <- xx[geo_code==zz$geo_code[i] & REF_DATE==zz$annee[i] & Statistics==met[[zz$metric[i]]],VALUE]
      stopifnot(length(w)==1,isTRUE(all.equal(w,zz$valeur[i])))
    }
  }
  cat("Indices détaillés vérifiés.\n")
}
message("Reproduction V03 terminée : ",out)
