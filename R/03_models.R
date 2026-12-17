###############################################################################
# 03_models.R
# All statistical models, estimated marginal means, mean separation and the
# chilling-requirement estimates reported in the paper.
#
# For each experiment (long-cane, cuttings 2024-25, cuttings 2025-26) separately:
#
#  AUPC            generalized least squares, genotype x chilling as fixed effects,
#                  separate residual variances per chilling level AND per genotype:
#                    gls(AUPC ~ Geno * Chill,
#                        weights = varComb(varIdent(~1 | Chill), varIdent(~1 | Geno)))
#                  Both variance terms are tested by likelihood ratio on ML fits.
#
#  Final budbreak  bud counts (broken / not broken) in a GLM with the same factorial
#                  structure: quasi-binomial for the long-cane experiment (Pearson
#                  dispersion 2.06), binomial for the two cutting experiments (1.15,
#                  1.27). In the cuttings, 11 genotype x chilling cells had no bud or
#                  every bud broken in all replicates (complete separation), which
#                  gives them no usable standard error. Any comparison involving such
#                  a cell is tested instead by Fisher's exact test on the pooled bud
#                  counts, Holm-adjusted within its family of comparisons. These
#                  cells are marked with a dagger in the tables and figures.
#
#  Mean separation Tukey-adjusted pairwise comparisons of estimated marginal means
#                  (emmeans). Compact letters are relabelled so that 'a' is always
#                  the HIGHEST mean in its group.
#                    - genotypes compared within each chilling level  -> Tables 2, 3
#                    - chilling levels compared within each genotype  -> Figs. 4, 5
#
#  Chilling        within each genotype, consecutive chilling levels are compared
#  requirement     (emmeans "consec" contrasts, multivariate-t adjustment). The
#                  requirement is the FIRST interval across which AUPC rose
#                  significantly (P < 0.05). The paper uses AUPC only; the same rule
#                  applied to final budbreak is saved for reference.
#
#  30% estimate    the first chilling level at which final budbreak reached 30%
#                  (operational estimate for comparison with Carter et al. 2006).
#
#  Table 4         2025-26 cuttings only: additive binomial model (Geno + Chill),
#                  because the genotype x chilling interaction for final budbreak
#                  was not significant (likelihood ratio P = 0.12).
#
# Outputs (results/)
#   model_statistics.csv        interaction tests, dispersion, variance-term tests
#   emm_within_genotype.csv     EMMs, SEs and letters by chilling level within
#                               genotype (Figs. 4 and 5)
#   emm_within_chill.csv        EMMs, SEs and letters by genotype within chilling
#                               level (Tables 2 and 3)
#   consecutive_contrasts.csv   every consecutive comparison and the test used
#   chilling_requirement.csv    first significant interval per genotype
#   operational_30pct.csv       first chilling level reaching 30% final budbreak
#   table4_main_effects.csv     additive-model means and letters (Table 4)
###############################################################################

## ---- model fitting -------------------------------------------------------------
fit_aupc <- function(d, method = "REML") {
  gls(AUPC ~ Geno * Chill, data = d, method = method,
      weights = varComb(varIdent(form = ~ 1 | Chill), varIdent(form = ~ 1 | Geno)))
}
fit_final <- function(d, code, formula = cbind(succ, fail) ~ Geno * Chill) {
  if (code == "LONGCANE") glm(formula, family = quasibinomial, data = d)
  else                    glm(formula, family = binomial,      data = d)
}
## gls objects do not store their data; emmeans needs it passed explicitly.
emm_of <- function(m, d, spec, resp) {
  if (resp == "AUPC") emmeans(m, spec, data = d, mode = "satterthwaite")
  else                emmeans(m, spec)
}

## ---- pooled bud counts per cell and the separation flag -----------------------
cell_counts <- function(d) {
  ag <- aggregate(cbind(succ, TB) ~ Geno + Chill, data = d, FUN = sum)
  ag$Geno  <- as.character(ag$Geno)
  ag$Chill <- as.numeric(as.character(ag$Chill))
  ag$pct   <- 100 * ag$succ / ag$TB
  ag$separated <- ag$succ == 0 | ag$succ == ag$TB     # all 0% or all 100%
  ag
}
fisher_p <- function(ag, g1, c1, g2, c2) {
  a <- ag[ag$Geno == g1 & ag$Chill == c1, ]
  b <- ag[ag$Geno == g2 & ag$Chill == c2, ]
  fisher.test(matrix(c(a$succ, a$TB - a$succ, b$succ, b$TB - b$succ), 2))$p.value
}
is_sep <- function(ag, g, ch) ag$separated[ag$Geno == g & ag$Chill == ch]

## ---- parse emmeans contrast labels ------------------------------------------------
## emmeans writes "Chill66 - Chill0" for chilling levels and "(A-2491T) - Natchez"
## for genotypes (names containing '-' are wrapped in parentheses).
split_contrast <- function(lbl) {
  lapply(strsplit(as.character(lbl), " - ", fixed = TRUE),
         function(z) gsub("^\\(|\\)$", "", sub("^Chill", "", z)))
}

## ---- compact letters with 'a' on the highest mean -----------------------------
## p     named vector of pairwise P values, names "level1|level2"
## means named vector of the means being compared
## multcompLetters assigns letters in the order groups are met, which need not put
## 'a' on the top mean, so the letter groups are renamed in order of descending mean.
letters_high_a <- function(p, means) {
  lv  <- names(means)
  key <- setNames(paste0("L", seq_along(lv)), lv)       # letter-safe level names
  pp  <- p
  names(pp) <- vapply(strsplit(names(p), "|", fixed = TRUE),
                      function(z) paste(key[z], collapse = "-"), character(1))
  pp[is.na(pp)] <- 1
  lt <- multcompLetters(pp)$Letters[key]
  ord <- key[names(sort(means, decreasing = TRUE))]
  old <- unique(unlist(strsplit(paste(lt[ord], collapse = ""), "")))
  map <- setNames(letters[seq_along(old)], old)
  out <- vapply(lt, function(x) paste(sort(map[strsplit(x, "")[[1]]]), collapse = ""),
                character(1))
  setNames(out, lv)
}

## ---- one family of Tukey comparisons -> letters ------------------------------------
## within = "Geno": compare chilling levels within each genotype (figures)
## within = "Chill": compare genotypes within each chilling level (tables)
## Pairs involving a separated cell (cuttings, final budbreak) get Fisher's exact
## test on pooled counts instead, Holm-adjusted over those pairs in the family.
family_letters <- function(m, d, resp, within, ag, use_fisher) {
  other <- setdiff(c("Geno", "Chill"), within)
  em <- emm_of(m, d, as.formula(paste("~", other, "|", within)), resp)
  e  <- as.data.frame(if (resp == "AUPC") em else regrid(em, transform = "response"))
  names(e)[names(e) %in% c("emmean", "prob", "response")] <- "est"
  pw <- as.data.frame(pairs(em, adjust = "tukey"))
  out <- list()
  for (k in unique(as.character(e[[within]]))) {
    s  <- pw[as.character(pw[[within]]) == k, ]
    lv <- split_contrast(s$contrast)
    p  <- setNames(s$p.value, vapply(lv, paste, character(1), collapse = "|"))
    if (use_fisher) {
      cell <- function(z) if (within == "Geno") list(k, z) else list(z, k)
      sep_pair <- vapply(lv, function(z) {
        a <- cell(z[1]); b <- cell(z[2])
        is_sep(ag, a[[1]], as.numeric(a[[2]])) | is_sep(ag, b[[1]], as.numeric(b[[2]]))
      }, logical(1))
      if (any(sep_pair)) {
        fp <- vapply(lv[sep_pair], function(z) {
          a <- cell(z[1]); b <- cell(z[2])
          fisher_p(ag, a[[1]], as.numeric(a[[2]]), b[[1]], as.numeric(b[[2]]))
        }, numeric(1))
        p[sep_pair] <- p.adjust(fp, method = "holm")
      }
    }
    ek <- e[as.character(e[[within]]) == k, ]
    means <- setNames(ek$est, as.character(ek[[other]]))
    ek$letter <- letters_high_a(p, means)[as.character(ek[[other]])]
    out[[k]] <- ek
  }
  r <- do.call(rbind, out)
  scale <- if (resp == "AUPC") 1 else 100              # proportions -> percent
  data.frame(genotype = as.character(r$Geno), chill_h = as.numeric(as.character(r$Chill)),
             emm = r$est * scale, se = r$SE * scale, letter = r$letter)
}

## ---- chilling requirement: first significant consecutive rise -------------------
consecutive <- function(m, d, resp, ag, use_fisher) {
  em <- emm_of(m, d, ~ Chill | Geno, resp)
  ct <- as.data.frame(contrast(em, "consec", adjust = "mvt"))
  ct$test <- "consecutive contrast, mvt-adjusted"
  ct$p_used <- ct$p.value
  if (use_fisher) {
    for (g in GENO) {
      i  <- which(as.character(ct$Geno) == g)
      lv <- split_contrast(ct$contrast[i])
      sep_pair <- vapply(lv, function(z) is_sep(ag, g, as.numeric(z[1])) |
                                         is_sep(ag, g, as.numeric(z[2])), logical(1))
      if (any(sep_pair)) {
        fp <- vapply(lv[sep_pair], function(z)
          fisher_p(ag, g, as.numeric(z[1]), g, as.numeric(z[2])), numeric(1))
        ## Holm over ALL consecutive comparisons of this genotype
        ct$p_used[i[sep_pair]] <- p.adjust(fp, method = "holm", n = length(i))
        ct$test[i[sep_pair]] <- "Fisher exact on pooled bud counts, Holm-adjusted"
      }
    }
  }
  lv <- split_contrast(ct$contrast)
  data.frame(genotype = as.character(ct$Geno),
             from_h = vapply(lv, function(z) as.numeric(z[2]), numeric(1)),
             to_h   = vapply(lv, function(z) as.numeric(z[1]), numeric(1)),
             estimate = ct$estimate, p_value_contrast = ct$p.value,
             test = ct$test, p_used = ct$p_used)
}
first_rise <- function(cc) {
  do.call(rbind, lapply(GENO, function(g) {
    s <- cc[cc$genotype == g, ]
    h <- which(s$p_used < 0.05 & s$estimate > 0)[1]
    data.frame(genotype = g,
               cr_lower_h = if (is.na(h)) NA else s$from_h[h],
               cr_upper_h = if (is.na(h)) NA else s$to_h[h],
               p = if (is.na(h)) NA else s$p_used[h])
  }))
}

## ---- run everything ----------------------------------------------------------------
stats <- list(); within_g <- list(); within_c <- list(); consec <- list()
cr <- list(); op30 <- list()

for (code in names(DS)) {
  d  <- DS[[code]]
  ag <- cell_counts(d)
  message("  ", unname(EXP[code]), ": fitting models")

  ## AUPC: heterogeneous-variance GLS, and the two variance-term tests (ML fits)
  m_aupc <- fit_aupc(d)
  m_eq   <- gls(AUPC ~ Geno * Chill, data = d, method = "ML")
  m_ch   <- gls(AUPC ~ Geno * Chill, data = d, method = "ML",
                weights = varIdent(form = ~ 1 | Chill))
  m_both <- fit_aupc(d, method = "ML")
  lr_chill <- anova(m_eq, m_ch)$`p-value`[2]       # chill term vs equal variance
  lr_geno  <- anova(m_ch, m_both)$`p-value`[2]     # genotype term added to chill term

  ## Final budbreak
  m_fin <- fit_final(d, code)
  m_add <- fit_final(d, code, cbind(succ, fail) ~ Geno + Chill)
  m_bin <- glm(cbind(succ, fail) ~ Geno * Chill, family = binomial, data = d)
  disp  <- sum(residuals(m_bin, type = "pearson")^2) / df.residual(m_bin)
  p_gxc_final <- if (code == "LONGCANE") anova(m_add, m_fin, test = "F")$`Pr(>F)`[2]
                 else anova(m_add, m_fin, test = "LRT")$`Pr(>Chi)`[2]

  stats[[code]] <- data.frame(
    experiment = unname(EXP[code]),
    aupc_model = "GLS, varComb(varIdent ~1|Chill, varIdent ~1|Geno), REML",
    aupc_GxC_p = anova(m_aupc)["Geno:Chill", "p-value"],
    aupc_lrt_chill_variance_p = lr_chill,
    aupc_lrt_genotype_variance_p = lr_geno,
    final_model = if (code == "LONGCANE") "quasi-binomial GLM" else
                  "binomial GLM; Fisher exact for separated cells",
    pearson_dispersion = disp,
    final_GxC_p = p_gxc_final,
    final_GxC_test = if (code == "LONGCANE") "F test (quasi)" else "likelihood ratio",
    separated_cells = sum(ag$separated))

  use_f <- function(resp) resp == "FINAL" && code != "LONGCANE"
  for (resp in c("AUPC", "FINAL")) {
    m <- if (resp == "AUPC") m_aupc else m_fin
    wg <- family_letters(m, d, resp, "Geno",  ag, use_f(resp))
    wc <- family_letters(m, d, resp, "Chill", ag, use_f(resp))
    sep <- paste(wg$genotype, wg$chill_h) %in% paste(ag$Geno, ag$Chill)[ag$separated]
    wg$separated <- resp == "FINAL" & sep
    wc$separated <- resp == "FINAL" &
                    paste(wc$genotype, wc$chill_h) %in% paste(ag$Geno, ag$Chill)[ag$separated]
    ## No usable SE for a separated cell: blank it (no error bar is drawn)
    wg$se[wg$separated] <- NA; wc$se[wc$separated] <- NA
    within_g[[paste(code, resp)]] <- cbind(experiment = unname(EXP[code]), response = resp, wg)
    within_c[[paste(code, resp)]] <- cbind(experiment = unname(EXP[code]), response = resp, wc)

    cc <- consecutive(m, d, resp, ag, use_f(resp))
    consec[[paste(code, resp)]] <- cbind(experiment = unname(EXP[code]), response = resp, cc)
    cr[[paste(code, resp)]] <- cbind(experiment = unname(EXP[code]), response = resp,
                                     used_in_paper = resp == "AUPC", first_rise(cc))
  }

  ## 30% operational estimate from observed (pooled) final budbreak
  op30[[code]] <- do.call(rbind, lapply(GENO, function(g) {
    a <- ag[ag$Geno == g, ]; a <- a[order(a$Chill), ]
    h <- which(a$pct >= 30)[1]
    data.frame(experiment = unname(EXP[code]), genotype = g,
               first_chill_at_30pct_h = if (is.na(h)) NA else a$Chill[h],
               max_final_budbreak_pct = max(a$pct))
  }))
}

bind <- function(x) { r <- do.call(rbind, x); rownames(r) <- NULL; r }
write_out(bind(stats),    "model_statistics.csv")
write_out(bind(within_g), "emm_within_genotype.csv")
write_out(bind(within_c), "emm_within_chill.csv")
write_out(bind(consec),   "consecutive_contrasts.csv")
write_out(bind(cr),       "chilling_requirement.csv")
write_out(bind(op30),     "operational_30pct.csv")

## ---- Table 4: additive model, 2025-26 cuttings, final budbreak ---------------------
d  <- DS$Y2
m4 <- glm(cbind(succ, fail) ~ Geno + Chill, family = binomial, data = d)
t4 <- do.call(rbind, lapply(c("Geno", "Chill"), function(f) {
  em <- emmeans(m4, as.formula(paste("~", f)))
  e  <- as.data.frame(regrid(em, transform = "response"))
  pw <- as.data.frame(pairs(em, adjust = "tukey"))
  p  <- setNames(pw$p.value, vapply(split_contrast(pw$contrast), paste, character(1),
                                    collapse = "|"))
  means <- setNames(e$prob, as.character(e[[f]]))
  data.frame(factor = if (f == "Geno") "Genotype" else "Chill (h)",
             level = as.character(e[[f]]), final_budbreak_pct = 100 * e$prob,
             letter = letters_high_a(p, means)[as.character(e[[f]])])
}))
write_out(t4, "table4_main_effects.csv")
