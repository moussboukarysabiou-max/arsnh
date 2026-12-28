#!/usr/bin/env Rscript
# ARSNH — Référence statistique indépendante pour les fixtures dyadiques.
# Usage: Rscript tests/laboratoire/reference-dyades.R
# Dépendances: R >= 4.1.0; packages de base uniquement.
# Les données sont synthétiques et ne constituent pas des observations humaines.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args, value = TRUE)
script_path <- if (length(file_arg)) sub("^--file=", "", file_arg[[1]]) else "tests/laboratoire/reference-dyades.R"
script_dir <- dirname(normalizePath(script_path, mustWork = FALSE))
input <- file.path(script_dir, "dyades-diversite-synthetiques.csv")
output <- file.path(script_dir, "resultats-reference-R.json")

d <- read.csv(input, stringsAsFactors = FALSE, na.strings = c("", "NA"), check.names = FALSE)
maternal <- paste0("m", 1:10)
child <- paste0("c", 1:8)
required <- c("id", "age_mere_ans", "age_enfant_mois", "enceinte", maternal, child)
missing_cols <- setdiff(required, names(d))
if (length(missing_cols)) stop("Colonnes absentes: ", paste(missing_cols, collapse = ", "))
if (anyDuplicated(d$id)) stop("Identifiants dupliqués.")
if (anyNA(d[, required])) stop("Valeurs manquantes dans le jeu de validation.")
if (!all(unlist(d[, c(maternal, child)]) %in% c(0, 1))) stop("Indicateurs non binaires.")
if (!all(d$age_mere_ans >= 15 & d$age_mere_ans <= 49)) stop("Âge maternel hors critères.")
if (!all(d$age_enfant_mois >= 6 & d$age_enfant_mois <= 23 & d$age_enfant_mois == floor(d$age_enfant_mois))) stop("Âge enfant hors critères (6 à 23 mois révolus).")
if (!all(d$enceinte == 0)) stop("Grossesse détectée.")

sm <- rowSums(d[, maternal])
sc <- rowSums(d[, child])
bm <- sm >= 5
bc <- sc >= 5
tab <- table(factor(bm, levels = c(FALSE, TRUE)), factor(bc, levels = c(FALSE, TRUE)))
agreement <- mean(bm == bc)
rho <- cor(sm, sc, method = "pearson")

cat(sprintf("R version: %s\n", getRversion()))
cat(sprintf("N: %d\n", nrow(d)))
cat("Maternal scores:", paste(sm, collapse = ", "), "\n")
cat("Child scores:", paste(sc, collapse = ", "), "\n")
cat(sprintf("Categorical agreement: %.10f\n", agreement))
cat(sprintf("Pearson correlation: %.10f\n", rho))
cat("Contingency table (rows mother FALSE/TRUE; columns child FALSE/TRUE):\n")
print(tab)

# JSON minimal généré sans dépendance externe.
json <- sprintf(
  '{\n  "reference_engine": "R %s",\n  "n": %d,\n  "maternal_score": [%s],\n  "child_score": [%s],\n  "agreement_count": %d,\n  "agreement_proportion": %.10f,\n  "pearson_correlation": %.10f\n}\n',
  getRversion(), nrow(d), paste(sm, collapse = ", "),
  paste(sc, collapse = ", "), sum(bm == bc), agreement, rho
)
writeLines(json, output, useBytes = TRUE)
cat("Reference JSON written to:", output, "\n")
