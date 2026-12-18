###############################################################################
# 00_setup.R
# Shared settings for every analysis script: packages, file paths, constants.
#
# Sourced by run_all.R. Every other script in R/ assumes this file has run.
###############################################################################

## ---- packages ----------------------------------------------------------------
## nlme          generalized least squares (gls) with unequal residual variances
## emmeans       estimated marginal means, Tukey comparisons, Dunnett comparisons with 0 h
## multcompView  compact letter displays (the a / b / ab groupings)
## readxl        reads the hourly temperature workbook
## The versions used for the published analysis are listed in README.md.
pkgs <- c("nlme", "emmeans", "multcompView", "readxl")
missing_pkgs <- pkgs[!pkgs %in% rownames(installed.packages())]
if (length(missing_pkgs)) {
  install.packages(missing_pkgs, repos = "https://cloud.r-project.org")
}
suppressPackageStartupMessages(invisible(lapply(pkgs, library, character.only = TRUE)))
emm_options(msg.interaction = FALSE)   # silence the "results may be misleading" note

## ---- text encoding -------------------------------------------------------------
## Labels contain curly quotes, the registered-trademark sign and a dagger. A UTF-8
## locale makes R write them as characters rather than "<U+2018>" codes. (R 4.2 and
## later on Windows is UTF-8 already; on Linux/macOS this sets it explicitly.)
if (.Platform$OS.type != "windows") invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))

## ---- paths (relative to the repository root) --------------------------------
## run_all.R sets the working directory to the repository root before sourcing,
## so these relative paths work on any computer.
PATH <- list(
  longcane = "data/raw/longcane_raw.csv",
  cut_y1   = "data/raw/cuttings_2024-25_raw.csv",
  cut_y2   = "data/raw/cuttings_2025-26_raw.csv",
  chill    = "data/raw/chill_map_hourly_2024-26.xlsx",
  results  = "results",      # machine-readable outputs (CSV), read by the figure code
  tables   = "tables"        # Tables 1-4 as they appear in the paper
)
dir.create(PATH$results, showWarnings = FALSE)
dir.create(PATH$tables,  showWarnings = FALSE)

## ---- constants ---------------------------------------------------------------
## Genotype codes as they appear in the raw data, in the order used throughout.
GENO <- c("A-2491T", "Natchez", "Navaho", "Ouachita", "Ponca", "Von")

## Display names used in the tables. 'Ponca' is the trade name Sweet-Ark(R) 'Ponca'.
## Non-ASCII characters are written as \u escapes so this file reads correctly
## on Windows machines whose default encoding is not UTF-8.
GENO_LABEL <- c("A-2491T"  = "A-2491T",
                "Natchez"  = "\u2018Natchez\u2019",
                "Navaho"   = "\u2018Navaho\u2019",
                "Ouachita" = "\u2018Ouachita\u2019",
                "Ponca"    = "Sweet-Ark\u00ae \u2018Ponca\u2019",
                "Von"      = "\u2018Von\u2019")

## Experiment codes and their full names (used in every results file).
EXP <- c(LONGCANE = "Long-cane",
         Y1       = "Field cuttings 2024-25",
         Y2       = "Field cuttings 2025-26")

## Chilling levels (h).
##  Long-cane: hours of artificial chilling in darkened walk-in coolers.
##  Cuttings : Modified Weinberger chill at 0800 HR on each collection date
##             (0-7.2 C, accumulated from the first hour at or below -2.2 C).
##             These are recomputed from the hourly temperatures in 02_chill.R,
##             which stops with an error if they disagree.
CHILL <- list(LONGCANE = c(0, 168, 336, 504, 672, 840),
              Y1       = c(0, 66, 191, 295, 414, 529, 668),
              Y2       = c(0, 216, 276, 379, 579, 646, 705))

## Collection dates of the field cuttings (Treatment 0-6 in the raw files).
COLLECTION <- list(
  Y1 = as.Date(c("2024-11-25", "2024-12-09", "2024-12-23", "2025-01-06",
                 "2025-01-20", "2025-02-03", "2025-02-17")),
  Y2 = as.Date(c("2025-11-24", "2025-12-15", "2025-12-29", "2026-01-12",
                 "2026-02-03", "2026-02-16", "2026-03-02")))

## ---- small helpers -----------------------------------------------------------
## Round half up (R's round() rounds half to even: round(374.5) is 374).
## The paper rounds half up, so 374.5 is printed as 375.
round_half_up <- function(x, digits = 0) {
  z <- abs(x) * 10^digits
  z <- floor(z + 0.5 + 1e-9)
  sign(x) * z / 10^digits + 0          # "+ 0" turns -0 into 0
}

## Write a data frame to results/ or tables/ as UTF-8 CSV, without row names.
write_out <- function(df, file, dir = PATH$results) {
  write.csv(df, file.path(dir, file), row.names = FALSE, fileEncoding = "UTF-8")
  message("  wrote ", file.path(dir, file))
}
