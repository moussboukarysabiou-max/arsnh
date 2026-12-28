# Références numériques indépendantes calculées avec R base/stats.
options(digits = 16)
near <- function(observed, expected, tol = 1e-10, label = "test") {
  if (!is.finite(observed) || abs(observed - expected) > tol * max(1, abs(expected)))
    stop(sprintf("%s : obtenu %.16g ; attendu %.16g", label, observed, expected))
}
fisher <- fisher.test(matrix(c(1, 9, 11, 3), nrow = 2), alternative = "two.sided")$p.value
near(fisher, 0.0027594561852200836, label = "Fisher exact bilatéral")
near(2 * pt(-abs(2.228138851986274), df = 10), 0.05, label = "Loi t bilatérale")
near(pf(4.5, df1 = 2, df2 = 10, lower.tail = FALSE), (10 / 19)^5, label = "Loi F supérieure")
near(pchisq(6.666666666666667, df = 1, lower.tail = FALSE), 0.009823274507519235, label = "Loi Chi-deux supérieure")
x <- c(2, 4, 5, 7, 8); y <- c(1, 2, 2, 3)
wt <- t.test(x, y, var.equal = FALSE)
near(unname(wt$statistic), 2.7994168488950604, label = "Welch t")
near(unname(wt$parameter), 5.109473194196602, label = "Welch ddl")
near(wt$p.value, 0.0371221720144714, label = "Welch p")
g <- list(c(2, 4, 5, 7, 8), c(1, 2, 2, 3), c(6, 8, 9, 12, 13, 14))
d <- data.frame(value = unlist(g), group = factor(rep(seq_along(g), lengths(g))))
wa <- oneway.test(value ~ group, data = d, var.equal = FALSE)
near(unname(wa$statistic), 19.616246584953252, label = "Welch ANOVA F")
near(unname(wa$parameter[2]), 7.077375566098302, label = "Welch ANOVA ddl")
near(wa$p.value, 0.0012975792120901329, label = "Welch ANOVA p")
kw <- kruskal.test(value ~ group, data = d)
near(unname(kw$statistic), 10.296516516516522, tol = 1e-8, label = "Kruskal-Wallis H")
near(cor(c(1, 2, 3, 4), c(2, 4, 6, 8), method = "pearson"), 1, label = "Pearson r")

# Tests non paramétriques : mêmes groupes que le banc JavaScript, recalculés sous R.
g_mw <- list(c(1, 2, 2, 3), c(2, 3, 4, 4))
mw_ref <- wilcox.test(g_mw[[1]], g_mw[[2]], exact = FALSE, correct = TRUE)
near(mw_ref$p.value, 0.13416918012812584, tol = 1e-8, label = "Mann-Whitney p avec ex aequo")
g_kw <- list(c(1, 2, 2, 3), c(2, 3, 4, 4), c(5, 6, 6, 7))
kw_ref <- kruskal.test(g_kw)
near(unname(kw_ref$statistic), 8.762544802867387, tol = 1e-8, label = "Kruskal-Wallis H corrige")
near(kw_ref$p.value, 0.012509431471820022, tol = 1e-8, label = "Kruskal-Wallis p")
# Régression logistique : 5 niveaux de X, 8 observations par niveau.
xg <- rep(-2:2, each = 8)
events_by_group <- c(1, 2, 4, 6, 7)
yg <- unlist(lapply(events_by_group, function(e) c(rep(1, e), rep(0, 8-e))))
glm_ref <- glm(yg ~ xg, family = binomial())
glm_sum <- summary(glm_ref)
near(unname(coef(glm_ref)[2]), 1.012001065497741, tol = 1e-7, label = "Logistique pente")
near(exp(unname(coef(glm_ref)[2])), 2.751100643201572, tol = 1e-7, label = "Logistique OR")
near(unname(glm_sum$coefficients[2, 2]), 0.320654825805628, tol = 1e-7, label = "Logistique ET")
near(exp(unname(confint.default(glm_ref)[2, 1])), 1.467454336116204, tol = 1e-6, label = "Logistique IC bas OR")
near(exp(unname(confint.default(glm_ref)[2, 2])), 5.157608358059847, tol = 1e-6, label = "Logistique IC haut OR")
null_ref <- glm(yg ~ 1, family = binomial())
lr_ref <- 2 * (as.numeric(logLik(glm_ref)) - as.numeric(logLik(null_ref)))
near(lr_ref, 14.276756653590176, tol = 1e-7, label = "Logistique rapport de vraisemblance")
near(pchisq(lr_ref, df = 1, lower.tail = FALSE), 0.00015780147072235294,
     tol = 1e-8, label = "Logistique p globale")
# Régression linéaire multiple : jeu de référence simple, sans dépendance externe.
x <- 1:6
y <- c(2, 4, 5, 4, 5, 7)
lm_ref <- lm(y ~ x)
lm_sum <- summary(lm_ref)
near(unname(coef(lm_ref)[1]), 1.8, label = "Régression linéaire intercept")
near(unname(coef(lm_ref)[2]), 0.7714285714285714, label = "Régression linéaire pente")
near(lm_sum$r.squared, 0.7714285714285716, label = "Régression linéaire R2")
near(unname(lm_sum$fstatistic[1]), 13.5, label = "Régression linéaire F")
near(pf(lm_sum$fstatistic[1], lm_sum$fstatistic[2], lm_sum$fstatistic[3], lower.tail = FALSE),
     0.021311641128756696, label = "Régression linéaire p")


# Concordance des scores et accord catégoriel mère-enfant.
score_m <- c(1, 2, 3, 4, 5)
score_c <- c(5, 4, 3, 2, 1)
near(unname(cor(score_m, score_c, method = "spearman")), -1,
     label = "Spearman rho dyadique")
tab <- matrix(c(1, 1, 1, 1), nrow = 2, byrow = TRUE)
po <- sum(diag(tab)) / sum(tab)
row_p <- rowSums(tab) / sum(tab)
col_p <- colSums(tab) / sum(tab)
pe <- sum(row_p * col_p)
kappa_ref <- (po - pe) / (1 - pe)
near(po, 0.5, label = "Accord observé dyadique")
near(kappa_ref, 0, label = "Kappa dyadique")

# Brown-Forsythe (Levene centré sur les médianes) et tableau de contingence.
bf_groups <- list(c(2,4,5,7,8), c(1,2,2,3), c(6,8,9,12,13,14))
bf_dev <- unlist(lapply(bf_groups, function(z) abs(z - median(z))))
bf_group <- factor(rep(seq_along(bf_groups), lengths(bf_groups)))
bf_ref <- oneway.test(bf_dev ~ bf_group, var.equal=TRUE)
tab_ch <- matrix(c(10,20,30,40,15,25), nrow=2, byrow=TRUE)
ch_ref <- suppressWarnings(chisq.test(tab_ch, correct=FALSE))

# Bornes d'éligibilité : mère 15-49 ans, enfant 6-23 mois révolus,
# statut non enceinte. Les bornes sont testées explicitement.
mother_age <- c(14, 15, 49, 50, 28, 28)
child_months <- c(12, 12, 12, 12, 5, 24)
pregnancy <- c(0, 0, 0, 0, 0, 0)
eligible <- mother_age >= 15 & mother_age <= 49 &
            child_months >= 6 & child_months <= 23 &
            child_months == floor(child_months) & pregnancy == 0
stopifnot(identical(eligible, c(FALSE, TRUE, TRUE, FALSE, FALSE, FALSE)))

cat("R REFERENCE VALIDATION OK: Fisher, lois t/F/Chi-deux, Welch, ANOVA Welch, Kruskal-Wallis, Pearson, Spearman, kappa et éligibilité dyadique.\\n")


# Export machine-readable des références : consommé par les tests JavaScript.
# Les valeurs sont recalculées par R à chaque exécution CI.

# Diagnostics OLS sur un modèle multiple non singulier.
dx1 <- c(-3,-2,-1,0,1,2,3,4,5,6,7,8)
dx2 <- c(2,1,3,2,5,4,6,5,8,7,9,10)
dy <- c(4,3,5,4,7,6,8,7,11,9,12,13)
ols_diag_ref <- lm(dy ~ dx1 + dx2)
hat_ref <- hatvalues(ols_diag_ref)
cook_ref <- cooks.distance(ols_diag_ref)
rstudent_ref <- rstandard(ols_diag_ref) # résidu studentisé interne, comparable au calcul JS
dw_ref <- sum(diff(residuals(ols_diag_ref))^2)/sum(residuals(ols_diag_ref)^2)
vif_ref <- c(1/(1-summary(lm(dx1~dx2))$r.squared),
             1/(1-summary(lm(dx2~dx1))$r.squared))
bp_aux_ref <- lm(I(residuals(ols_diag_ref)^2) ~ dx1 + dx2)
bp_lm_ref <- length(dy)*summary(bp_aux_ref)$r.squared


# Références indépendantes pour diagnostics logistiques et validation croisée stratifiée.
# Jeu distinct sans observation exactement sur le seuil de classification.
logit_diag_events <- c(1,2,3,6,7)
logit_diag_y <- unlist(lapply(logit_diag_events,function(e)c(rep(1,e),rep(0,8-e))))
logit_diag_x <- xg
logit_diag_fit <- glm(logit_diag_y ~ logit_diag_x,family=binomial())
logit_prob_ref <- as.numeric(fitted(logit_diag_fit))
logit_diag_threshold <- 0.5
logit_pred_class <- as.integer(logit_prob_ref >= logit_diag_threshold)
logit_tp <- sum(logit_pred_class==1 & logit_diag_y==1)
logit_fp <- sum(logit_pred_class==1 & logit_diag_y==0)
logit_tn <- sum(logit_pred_class==0 & logit_diag_y==0)
logit_fn <- sum(logit_pred_class==0 & logit_diag_y==1)
logit_sens_ref <- logit_tp / sum(logit_diag_y==1)
logit_spec_ref <- logit_tn / sum(logit_diag_y==0)
logit_acc_ref <- (logit_tp+logit_tn)/length(logit_diag_y)
logit_brier_ref <- mean((logit_prob_ref-logit_diag_y)^2)
logit_auc_ref <- {
  pp <- logit_prob_ref[logit_diag_y==1]
  nn <- logit_prob_ref[logit_diag_y==0]
  sum(vapply(pp,function(a)sum(ifelse(a>nn,1,ifelse(a==nn,0.5,0))),numeric(1))) / (length(pp)*length(nn))
}
logit_sorted <- order(logit_prob_ref)
logit_k <- min(5,length(logit_diag_y))
logit_cal_ref <- do.call(rbind,lapply(0:(logit_k-1),function(g){
  ix <- logit_sorted[(floor(g*length(logit_diag_y)/logit_k)+1):floor((g+1)*length(logit_diag_y)/logit_k)]
  data.frame(pred=mean(logit_prob_ref[ix]),obs=mean(logit_diag_y[ix]))
}))
# Reproduction exacte de l'affectation déterministe des cinq plis du code JavaScript.
logit_assignment <- integer(length(logit_diag_y))
logit_assignment[which(logit_diag_y==0)] <- (seq_along(which(logit_diag_y==0))-1) %% 5
logit_assignment[which(logit_diag_y==1)] <- (seq_along(which(logit_diag_y==1))-1+1) %% 5
logit_cv_prob <- rep(NA_real_,length(logit_diag_y))
logit_cv_fold_beta <- matrix(NA_real_,nrow=5,ncol=2,
                             dimnames=list(paste0("fold_",1:5),c("intercept","slope")))
for (fold in 0:4) {
  train_ix <- which(logit_assignment!=fold)
  test_ix <- which(logit_assignment==fold)
  cv_train <- data.frame(y=logit_diag_y[train_ix],x=logit_diag_x[train_ix])
  cv_fit <- glm(y ~ x, data=cv_train, family=binomial())
  logit_cv_fold_beta[fold+1,] <- unname(coef(cv_fit))
  logit_cv_prob[test_ix] <- predict(cv_fit,newdata=data.frame(x=logit_diag_x[test_ix]),type="response")
}
write.table(logit_cv_fold_beta, "tests/logit-cv-fold-reference.tsv",
            sep="\t", quote=FALSE, col.names=TRUE, row.names=TRUE)
write.table(data.frame(observation=seq_along(logit_cv_prob),
                       y=logit_diag_y, fold=logit_assignment+1,
                       probability=logit_cv_prob),
            "tests/logit-cv-predictions-reference.tsv",
            sep="\t", quote=FALSE, col.names=TRUE, row.names=FALSE)
logit_cv_auc_ref <- {
  pp <- logit_cv_prob[logit_diag_y==1]
  nn <- logit_cv_prob[logit_diag_y==0]
  sum(vapply(pp,function(a)sum(ifelse(a>nn,1,ifelse(a==nn,0.5,0))),numeric(1))) / (length(pp)*length(nn))
}
logit_cv_brier_ref <- mean((logit_cv_prob-logit_diag_y)^2)
logit_cv_class <- as.integer(logit_cv_prob>=0.5)
logit_cv_sens_ref <- sum(logit_cv_class==1 & logit_diag_y==1)/sum(logit_diag_y==1)
logit_cv_spec_ref <- sum(logit_cv_class==0 & logit_diag_y==0)/sum(logit_diag_y==0)

reference_json <- sprintf(
  '{"fisher_p":%.17g,"welch_t":%.17g,"welch_df":%.17g,"welch_p":%.17g,"welch_anova_f":%.17g,"welch_anova_df2":%.17g,"welch_anova_p":%.17g,"kruskal_h":%.17g,"kruskal_p":%.17g,"pearson_r":%.17g,"spearman_rho":%.17g,"ols_intercept":%.17g,"ols_slope":%.17g,"ols_r2":%.17g,"ols_f":%.17g,"ols_p":%.17g,"logit_intercept":%.17g,"logit_slope":%.17g,"logit_or":%.17g,"logit_lr":%.17g,"logit_p":%.17g,"mw_u":%.17g,"mw_z":%.17g,"mw_p":%.17g,"kw_tie_h":%.17g,"kw_tie_p":%.17g,"kappa":%.17g,"agreement":%.17g,"bf_f":%.17g,"bf_df1":%.17g,"bf_df2":%.17g,"bf_p":%.17g,"chi2":%.17g,"chi2_p":%.17g,"cramers_v":%.17g,"chi_expected_min":%.17g,"chi_stdres_11":%.17g,"chi_stdres_23":%.17g,"ols_dw":%.17g,"ols_vif_x1":%.17g,"ols_vif_x2":%.17g,"ols_bp_lm":%.17g,"ols_bp_df":%.17g,"ols_bp_p":%.17g,"ols_lev_1":%.17g,"ols_cook_1":%.17g,"ols_rstudent_1":%.17g,"logit_auc":%.17g,"logit_brier":%.17g,"logit_sens":%.17g,"logit_spec":%.17g,"logit_acc":%.17g,"logit_cal1_pred":%.17g,"logit_cal1_obs":%.17g,"logit_cv_auc":%.17g,"logit_cv_brier":%.17g,"logit_cv_sens":%.17g,"logit_cv_spec":%.17g}',
  fisher, unname(wt$statistic), unname(wt$parameter), wt$p.value,
  unname(wa$statistic), unname(wa$parameter[2]), wa$p.value,
  unname(kw$statistic), kw$p.value,
  cor(c(1,2,3,4),c(2,4,6,8),method="pearson"),
  cor(score_m,score_c,method="spearman"),
  unname(coef(lm_ref)[1]), unname(coef(lm_ref)[2]), lm_sum$r.squared,
  unname(lm_sum$fstatistic[1]),
  pf(lm_sum$fstatistic[1],lm_sum$fstatistic[2],lm_sum$fstatistic[3],lower.tail=FALSE),
  unname(coef(glm_ref)[1]), unname(coef(glm_ref)[2]), exp(unname(coef(glm_ref)[2])),
  lr_ref, pchisq(lr_ref, df=1, lower.tail=FALSE),
  unname(mw_ref$statistic), abs(unname(mw_ref$statistic)-length(g_mw[[1]])*length(g_mw[[2]])/2+0.5) / sqrt(length(g_mw[[1]])*length(g_mw[[2]])/12*(sum(lengths(g_mw))+1-sum(table(unlist(g_mw))^3-table(unlist(g_mw)))/(sum(lengths(g_mw))*(sum(lengths(g_mw))-1)))),
  mw_ref$p.value, unname(kw_ref$statistic), kw_ref$p.value, kappa_ref, po,
  unname(bf_ref$statistic), unname(bf_ref$parameter[1]), unname(bf_ref$parameter[2]), bf_ref$p.value,
  unname(ch_ref$statistic), ch_ref$p.value, sqrt(unname(ch_ref$statistic)/(sum(tab_ch)*min(nrow(tab_ch)-1,ncol(tab_ch)-1))),
  min(ch_ref$expected), unname(ch_ref$stdres[1,1]), unname(ch_ref$stdres[2,3]),
  dw_ref, vif_ref[1], vif_ref[2], bp_lm_ref, 2, pchisq(bp_lm_ref,2,lower.tail=FALSE),
  unname(hat_ref[1]), unname(cook_ref[1]), unname(rstudent_ref[1]),
  logit_auc_ref, logit_brier_ref, logit_sens_ref, logit_spec_ref, logit_acc_ref,
  logit_cal_ref$pred[1], logit_cal_ref$obs[1],
  logit_cv_auc_ref, logit_cv_brier_ref, logit_cv_sens_ref, logit_cv_spec_ref
)
writeLines(reference_json, "tests/references-statistiques.json", useBytes=TRUE)


# Deuxième fixture OLS : observations à dispersion irrégulière et point à fort levier.
edge_x1 <- c(0,1,2,3,4,5,6,7,8,9,20)
edge_x2 <- c(2,1,4,3,5,7,6,9,8,10,4)
edge_y <- c(2,3,3,5,4,7,6,8,7,10,20)
edge_fit <- lm(edge_y ~ edge_x1 + edge_x2)
edge_res <- residuals(edge_fit)
edge_hat <- hatvalues(edge_fit)
edge_cook <- cooks.distance(edge_fit)
edge_rstudent <- rstandard(edge_fit)
write.table(data.frame(observation=seq_along(edge_y), leverage=edge_hat,
                       cook=edge_cook, studentized=edge_rstudent),
            "tests/ols-diagnostics-reference.tsv", sep="\t", quote=FALSE,
            row.names=FALSE, col.names=TRUE)
edge_vif <- c(1/(1-summary(lm(edge_x1~edge_x2))$r.squared),
              1/(1-summary(lm(edge_x2~edge_x1))$r.squared))
edge_dw <- sum(diff(edge_res)^2)/sum(edge_res^2)
edge_bp <- lm(I(edge_res^2) ~ edge_x1 + edge_x2)
edge_bp_lm <- length(edge_y)*summary(edge_bp)$r.squared
write.table(data.frame(durbin_watson=edge_dw, vif_x1=edge_vif[1],
                       vif_x2=edge_vif[2], bp_lm=edge_bp_lm,
                       bp_p=pchisq(edge_bp_lm,2,lower.tail=FALSE)),
            "tests/ols-diagnostics-summary.tsv", sep="\t", quote=FALSE,
            row.names=FALSE, col.names=TRUE)
