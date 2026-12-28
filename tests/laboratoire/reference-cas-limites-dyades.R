#!/usr/bin/env Rscript
# ARSNH — tests indépendants des critères limites du module dyadique.
# Données entièrement synthétiques. Usage: Rscript reference-cas-limites-dyades.R
script_arg <- grep("^--file=", commandArgs(FALSE), value=TRUE)
script_path <- if(length(script_arg)) sub("^--file=", "", script_arg[[1]]) else "tests/laboratoire/reference-cas-limites-dyades.R"
d <- read.csv(file.path(dirname(normalizePath(script_path, mustWork=FALSE)), "cas-limites-dyades.csv"),
              stringsAsFactors=FALSE, na.strings=c("", "NA"), check.names=FALSE)
mcols <- paste0("m",1:10); ccols <- paste0("c",1:8)
stopifnot(all(c("id","age_mere_ans","age_enfant_mois","enceinte",mcols,ccols) %in% names(d)))
ids <- trimws(ifelse(is.na(d$id),"",d$id))
freq <- table(ids[ids!=""])
dup_ids <- names(freq[freq>1])
duplicate_rows <- ids %in% dup_ids
eligible <- logical(nrow(d))
missing_eligibility <- 0L
not_eligible <- 0L
excluded <- 0L
for(i in seq_len(nrow(d))) {
  if(ids[i]=="") { excluded <- excluded+1L; next }
  if(duplicate_rows[i]) next
  ma <- d$age_mere_ans[i]; ca <- d$age_enfant_mois[i]; preg <- d$enceinte[i]
  if(is.na(ma) || is.na(ca) || is.na(preg) || !(preg %in% c(0,1))) {
    missing_eligibility <- missing_eligibility+1L
    excluded <- excluded+1L
    next
  }
  if(ma<15 || ma>49 || ca<6 || ca>=24 || ca!=floor(ca) || preg!=0) {
    not_eligible <- not_eligible+1L
    next
  }
  indicators <- unlist(d[i,c(mcols,ccols)], use.names=FALSE)
  if(anyNA(indicators) || !all(indicators %in% c(0,1))) {
    excluded <- excluded+1L
    next
  }
  eligible[i] <- TRUE
}
duplicates <- sum(duplicate_rows)
n_valid <- sum(eligible)
expected <- c(n_valid=4L, duplicates=2L, not_eligible=5L,
              missing_eligibility=1L, excluded=3L)
observed <- c(n_valid=n_valid, duplicates=duplicates,
              not_eligible=not_eligible, missing_eligibility=missing_eligibility,
              excluded=excluded)
print(observed)
if(!identical(as.integer(observed), as.integer(expected))) {
  stop("ÉCHEC : les résultats observés ne correspondent pas aux attendus.")
}
cat("SUCCÈS : critères limites vérifiés indépendamment.\n")
