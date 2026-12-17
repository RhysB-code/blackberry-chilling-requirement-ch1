# Blackberry chilling requirement: long canes vs. field cuttings

Data and code for **Chapter I, "Developing a Method for Phenotyping Blackberry
Chilling Requirement in Arkansas,"** of the MS thesis *Evaluating the Diversity of
Chilling Requirements Within University of Arkansas Division of Agriculture
Blackberry Germplasm* (Rhys Brock, University of Arkansas, 2026; advisor
Dr. Margaret Worthington).

The chapter compares two ways of phenotyping chilling requirement in six blackberry
cultivars: potted long-cane plants chilled in coolers, and dormant stem cuttings
collected from the field through two winters.

Everything in the chapter's statistics, Tables 1–4 and Figs. 1–5 is produced by
this repository from the raw data in `data/raw/`. A fresh run reproduces every
table cell exactly and every figure to within anti-aliasing of the published
version (checked by `python/verify.py`).

For a step-by-step walk-through of how each figure and table is made, see
**[GUIDE.md](GUIDE.md)**.

---

## Quick start

```bash
# 1. statistics and tables (R)
Rscript run_all.R

# 2. figures (Python)
python python/make_figures.py

# 3. check the output against the published chapter
python python/verify.py
```

Or all three at once: `bash reproduce.sh`. A full run takes under a minute.

Outputs:

| Folder | Contents |
|---|---|
| `results/` | every intermediate result as CSV (model statistics, estimated marginal means, letters, contrasts, chill series) |
| `tables/` | Tables 1–4 exactly as printed in the chapter (CSV, plus `tables.md`) |
| `figures/` | Figs. 1–5 as 600 dpi PNG |

`results/` and `figures/` are committed, so the figures can be redrawn in Python
without installing R.

---

## Requirements

**R** (4.3 or later) with `nlme`, `emmeans`, `multcompView` and `readxl`.
`R/00_setup.R` installs any that are missing.

**Python** (3.10 or later) with the packages in `requirements.txt`:

```bash
pip install -r requirements.txt
```

**Inter typeface.** The figures are set in [Inter](https://rsms.me/inter/).
Install it before drawing the figures (Debian/Ubuntu: `sudo apt install fonts-inter`;
Windows/macOS: download from the Inter releases page and install the `.otf`/`.ttf`
files), then clear matplotlib's font cache once:

```bash
python -c "import matplotlib, shutil; shutil.rmtree(matplotlib.get_cachedir())"
```

Without Inter the figures still draw (in DejaVu Sans) but text widths differ from
the published figures.

Versions used for the published analysis: R 4.3.3, nlme 3.1-164, emmeans 1.10.0,
multcompView 0.1-9, readxl 1.4.3; Python 3.13, matplotlib 3.11.2, pandas 3.0,
numpy 2.5, Pillow 13. The exact R session is recorded in `results/sessionInfo.txt`.

---

## The experiments

Six genotypes in each experiment: A-2491T, 'Natchez', 'Navaho', 'Ouachita',
Sweet-Ark® 'Ponca' and 'Von'.

| Experiment | Unit | Chilling levels (h) | Forcing | n |
|---|---|---|---|---|
| Long-cane | potted whole plant, chilled in darkened walk-in coolers (0–7.2 °C) | 0, 168, 336, 504, 672, 840 | 70 d, scored weekly | 6 plants |
| Field cuttings 2024–25 | six-node dormant stem cutting, field chilled | 0, 66, 191, 295, 414, 529, 668 | 42 d, scored weekly | 6 cuttings¹ |
| Field cuttings 2025–26 | as above | 0, 216, 276, 379, 579, 646, 705 | 42 d, scored weekly | 6 cuttings |

¹ n = 5 for 'Natchez' at 191 h and 'Ouachita' at 414 h (one cutting not recovered).

Field chill is the **Modified Weinberger** model: hours from 0 to 7.2 °C,
accumulated from the first hour at or below −2.2 °C (0100 HR 3 Dec 2024 and
0500 HR 30 Nov 2025), read at 0800 HR on each collection date.

## The analysis in one paragraph

Each experiment is analysed separately. Budbreak progress is summarized as the area
under the progress curve (**AUPC**, trapezoidal rule, untransformed) and analysed by
generalized least squares with genotype × chilling as fixed effects and separate
residual variances for each chilling level and each genotype (`nlme::gls` with
`varComb(varIdent(~1|Chill), varIdent(~1|Geno))`). **Final budbreak** is analysed as
bud counts in a GLM with the same structure: quasi-binomial for the long canes
(Pearson dispersion 2.06), binomial for the cuttings (1.15, 1.27). Cells where no
bud, or every bud, broke in all replicates (complete separation; 11 cells) have no
usable standard error, so comparisons involving them use Fisher's exact test on
pooled bud counts (Holm-adjusted). Means are estimated marginal means (`emmeans`),
separated by Tukey-adjusted comparisons with 'a' marking the highest mean. The
**chilling requirement** of each genotype is the first interval between consecutive
chilling levels across which AUPC rose significantly (P < 0.05, multivariate-t
adjustment). The first chilling level at which final budbreak reached 30% is
reported alongside as an operational estimate.

---

## Repository layout

```
run_all.R                      runs R/00 -> R/04 in order
reproduce.sh                   R, then the figures, then the checks
R/
  00_setup.R                   packages, paths, constants (genotypes, chill levels, dates)
  01_data.R                    raw data -> AUPC and final budbreak per unit; weekly means
  02_chill.R                   hourly temperatures -> chill models; Table 1 values; Fig. 1 data
  03_models.R                  all models, EMMs, Tukey letters, Fisher swaps, chilling requirement
  04_tables.R                  Tables 1-4 as printed
python/
  style.py                     shared figure style (Inter, colours, sizes)
  progress.py                  progress-curve panel and legend (Figs. 2, 3)
  dose.py                      chilling-response panels (Figs. 4, 5)
  fig1_temperature_chill.py    Fig. 1
  fig2_longcane_progress.py    Fig. 2
  fig3_cutting_progress.py     Fig. 3
  fig4_aupc.py                 Fig. 4
  fig5_final_budbreak.py       Fig. 5
  make_figures.py              all five figures
  verify.py                    compares tables and figures with the published chapter
data/raw/                      the four input files (see data/README.md)
results/                       intermediate results (CSV)
tables/                        Tables 1-4
figures/                       Figs. 1-5 (PNG, 600 dpi)
docs/published_figures/        the figures as published, for verify.py
tests/expected_tables/         the tables as published, for verify.py
```

## Using the code with your own data

The pipeline is written for this study's file layouts, but the method transfers.
To analyse another set of genotypes or chilling levels:

1. Put your data in the same column layout as the files in `data/raw/`
   (see `data/README.md`), or edit the loaders in `R/01_data.R`.
2. Change `GENO`, `CHILL` and `COLLECTION` in `R/00_setup.R`.
3. Run `Rscript run_all.R`. The results files in `results/` are general; the
   figure scripts use the same constants at the top of each file.

`R/03_models.R` contains the whole statistical method in one place and is
commented line by line.

## Citation

Brock R. 2026. Developing a method for phenotyping blackberry chilling requirement
in Arkansas. Chapter I in: Evaluating the diversity of chilling requirements within
University of Arkansas Division of Agriculture blackberry germplasm. MS thesis,
University of Arkansas, Fayetteville.

## License

Code: MIT (see `LICENSE`). Data in `data/raw/`: CC BY 4.0 — reuse with attribution
to the citation above.
