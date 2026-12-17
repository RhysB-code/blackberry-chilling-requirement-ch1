###############################################################################
# 01_data.R
# Read the three raw budbreak files and derive, for every experimental unit
# (one potted plant, or one six-node cutting):
#   succ   number of buds broken at the last weekly evaluation
#   fail   number of buds not broken
#   final  final percent budbreak
#   AUPC   area under the budbreak progress curve (trapezoidal rule)
#
# Outputs
#   results/units.csv          one row per experimental unit
#   results/weekly_means.csv   weekly mean percent budbreak +- SE (Figs. 2 and 3)
###############################################################################

## ---- AUPC by the trapezoidal rule (Shaner and Finney 1977) -------------------
## AUPC = sum over consecutive observations of (Y_i + Y_{i+1}) / 2 * (t_{i+1} - t_i)
## where Y is percent budbreak and t is days of forcing. The curve starts at the
## first weekly observation (day 7); no (0, 0) point is added.
aupc <- function(days, y) sum(diff(days) * (head(y, -1) + tail(y, -1)) / 2)

## ---- long-cane experiment (potted whole plants) -----------------------------
## Raw columns: Genotype, Treatment (0-5 = 0-840 h of chilling), Rep, Total_Buds,
## and weekly budbreak proportions 7Day_Potted_Budbreak ... 70Day_Potted_Budbreak.
## Only the budbreak columns are used; the floral-lateral columns are not.
load_longcane <- function(path) {
  d <- read.csv(path, check.names = FALSE, fileEncoding = "UTF-8-BOM")
  d <- d[!is.na(suppressWarnings(as.numeric(d$Total_Buds))), ]
  days <- seq(7, 70, by = 7)                               # 10 weekly scores, 70 d forcing
  M <- sapply(d[paste0(days, "Day_Potted_Budbreak")],
              function(x) as.numeric(as.character(x))) * 100   # proportion -> percent
  data.frame(
    exp   = "LONGCANE",
    Geno  = factor(d$Genotype, levels = GENO),
    Chill = factor(CHILL$LONGCANE[d$Treatment + 1], levels = CHILL$LONGCANE),
    Rep   = d$Rep,
    TB    = as.numeric(d$Total_Buds),
    weekly = I(M), days = I(matrix(days, nrow(d), length(days), byrow = TRUE)))
}

## ---- field-cutting experiments (six-node dormant stem cuttings) --------------
## Raw columns: Complement ID (genotype), Treatment (0-6 = collection 1-7), Rep,
## Total Buds, and weekly budbreak proportions for days 7-42. The 35-day column
## is spelled "35Day_Day_..." in the raw file; that is the original header.
## Two cuttings were not recovered in 2024-25 ('Natchez' at 191 h and 'Ouachita'
## at 414 h); their rows have no bud count and are dropped here, leaving n = 5.
load_cuttings <- function(path, code) {
  d <- read.csv(path, check.names = FALSE, fileEncoding = "UTF-8-BOM")
  names(d)[1] <- "Genotype"
  d$TB <- suppressWarnings(as.numeric(as.character(d$`Total Buds`)))
  d <- d[!is.na(d$TB), ]
  days <- c(7, 14, 21, 28, 35, 42)                          # 6 weekly scores, 42 d forcing
  cols <- c("7Day_Complement_Budbreak", "14Day_Complement_Budbreak",
            "21Day_Complement_Budbreak", "28Day_Complement_Budbreak",
            "35Day_Day_Complement_Budbreak", "42Day_Complement_Budbreak")
  M <- sapply(d[cols], function(x) as.numeric(as.character(x))) * 100
  data.frame(
    exp   = code,
    Geno  = factor(d$Genotype, levels = GENO),
    Chill = factor(CHILL[[code]][d$Treatment + 1], levels = CHILL[[code]]),
    Rep   = d$Rep,
    TB    = d$TB,
    weekly = I(M), days = I(matrix(days, nrow(d), length(days), byrow = TRUE)))
}

## ---- derive the responses -------------------------------------------------------
## Final budbreak is analysed as bud counts. The raw files hold proportions, so the
## number of buds broken is recovered as round(proportion x total buds).
add_responses <- function(d) {
  M <- d$weekly; days <- d$days[1, ]
  d$AUPC  <- apply(M, 1, function(y) aupc(days, y))
  d$final <- M[, ncol(M)]
  d$succ  <- round(d$final / 100 * d$TB)
  d$fail  <- d$TB - d$succ
  d
}

DS <- list(LONGCANE = add_responses(load_longcane(PATH$longcane)),
           Y1       = add_responses(load_cuttings(PATH$cut_y1, "Y1")),
           Y2       = add_responses(load_cuttings(PATH$cut_y2, "Y2")))

## Sanity checks: the design described in the paper.
stopifnot(nrow(DS$LONGCANE) == 216,      # 6 genotypes x 6 durations x 6 plants
          nrow(DS$Y1) == 250,            # 6 x 7 x 6, minus 2 cuttings not recovered
          nrow(DS$Y2) == 252)            # 6 x 7 x 6

## ---- results/units.csv ----------------------------------------------------------
units <- do.call(rbind, lapply(DS, function(d) data.frame(
  experiment = unname(EXP[d$exp]), genotype = d$Geno, chill_h = as.numeric(as.character(d$Chill)),
  rep = d$Rep, total_buds = d$TB, buds_broken = d$succ,
  final_budbreak_pct = round(d$final, 3), AUPC = round(d$AUPC, 3))))
write_out(units, "units.csv")

## ---- results/weekly_means.csv (Figs. 2 and 3) ------------------------------------
## Mean and standard error (SD / sqrt(n)) of percent budbreak at each weekly score,
## for every genotype x chilling level.
weekly <- do.call(rbind, lapply(DS, function(d) {
  days <- d$days[1, ]
  do.call(rbind, lapply(split(seq_len(nrow(d)), list(d$Geno, d$Chill), drop = TRUE),
    function(i) data.frame(
      experiment = unname(EXP[d$exp[1]]), genotype = as.character(d$Geno[i[1]]),
      chill_h = as.numeric(as.character(d$Chill[i[1]])), day = days,
      mean = colMeans(d$weekly[i, , drop = FALSE]),
      se   = apply(d$weekly[i, , drop = FALSE], 2, sd) / sqrt(length(i)),
      n    = length(i))))
}))
weekly <- weekly[order(weekly$experiment, match(weekly$genotype, GENO),
                       weekly$chill_h, weekly$day), ]
write_out(weekly, "weekly_means.csv")
