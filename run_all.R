###############################################################################
# run_all.R  --  reproduce every statistic and table in Chapter 1
#
#   Rscript run_all.R            (from the repository root)
#
# Steps, in order:
#   R/00_setup.R    packages, paths, constants
#   R/01_data.R     raw data -> per-unit AUPC and final budbreak, weekly means
#   R/02_chill.R    hourly temperatures -> chill models, Table 1 values, Fig. 1 data
#   R/03_models.R   GLS / GLM fits, EMMs, Tukey letters, chilling requirement
#   R/04_tables.R   Tables 1-4 as printed in the paper
#
# The figures are drawn afterwards in Python from the files written to results/:
#   python python/make_figures.py
# (or run both with:  bash reproduce.sh)
###############################################################################

## Work from the folder this script lives in, whatever the current directory is.
args <- commandArgs(trailingOnly = FALSE)
this <- sub("^--file=", "", args[grep("^--file=", args)])
if (length(this)) setwd(dirname(normalizePath(this)))

t0 <- Sys.time()
for (f in c("R/00_setup.R", "R/01_data.R", "R/02_chill.R", "R/03_models.R", "R/04_tables.R")) {
  message("\n== ", f)
  source(f, encoding = "UTF-8")
}

## Record the software versions used for this run.
writeLines(capture.output(sessionInfo()), file.path(PATH$results, "sessionInfo.txt"))
message("\nDone in ", round(difftime(Sys.time(), t0, units = "secs")), " s. ",
        "Now draw the figures:  python python/make_figures.py")
