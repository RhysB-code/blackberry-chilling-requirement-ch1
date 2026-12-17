#!/usr/bin/env bash
# Reproduce every statistic, table and figure of Chapter 1, then check the
# output against the published chapter.  Run from the repository root.
set -euo pipefail
cd "$(dirname "$0")"
Rscript run_all.R                 # statistics -> results/, tables -> tables/
python python/make_figures.py     # figures    -> figures/
python python/verify.py           # compare with the published tables and figures
