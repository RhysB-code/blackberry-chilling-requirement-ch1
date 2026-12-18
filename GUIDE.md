# Guide: reproducing every table and figure

This guide walks through the pipeline in the order it runs and explains, for each
table and figure, which data and which lines of code produce it. Run all commands
from the repository root.

```
data/raw/  --R/01_data.R-->  results/units.csv, weekly_means.csv
           --R/02_chill.R--> results/chill_*.csv, collection_chill.csv
results/   --R/03_models.R-> results/emm_*.csv, chilling_requirement.csv, ...
results/   --R/04_tables.R-> tables/Table1-4
results/   --python/*.py---> figures/Fig1-5
```

---

## Step 0 - set up (once)

1. Install R (≥ 4.3) and Python (≥ 3.10).
2. `pip install -r requirements.txt`
3. Install the **Inter** font and clear the matplotlib font cache (see README).
   Inter is what makes the figures match the published ones exactly.

## Step 1 - statistics and tables

```bash
Rscript run_all.R
```

### `R/01_data.R` - from raw scores to responses

For every plant or cutting:

* **Weekly percent budbreak** = proportion × 100 at each score (7, 14, … d).
* **AUPC** by the trapezoidal rule (Shaner and Finney 1977),
  `AUPC = Σ (Yᵢ + Yᵢ₊₁)/2 × (tᵢ₊₁ − tᵢ)`, from the first score (day 7) to the last
  (day 42 for cuttings, day 70 for long canes). Reported without a unit.
* **Final budbreak** = percent at the last score; buds broken =
  `round(proportion × total buds)`, buds not broken = total − broken.

Also writes `results/weekly_means.csv` - the mean and standard error
(SD/√n) of percent budbreak at each score, for each genotype × chilling level.
These are the points and bars of Figs. 2 and 5.

### `R/02_chill.R` - chill accumulation

* Reads the hourly temperatures and the four cumulative chill models from
  `data/raw/chill_map_hourly_2024-26.xlsx`.
* **Recomputes** the Modified Weinberger model (hours with 0 ≤ T ≤ 7.2 °C, counted
  from the first hour ≤ −2.2 °C) and the Yazzetti and Clark model (hours < 7 °C from
  the same start), and stops if either differs from the workbook.
* Reads each model at **08:00 on each collection date** → `collection_chill.csv`
  → **Table 1**, and checks that the MW values equal the chilling levels used in
  the analysis (0, 66, 191, … h).
* Writes daily mean/min/max temperature (`chill_daily.csv`) and the hourly chill
  series (`chill_hourly.csv`) for **Fig. 1**.

### `R/03_models.R` - the statistics

Run separately for each experiment.

**AUPC model.** `gls(AUPC ~ Geno * Chill, weights = varIdent(form = ~1|Chill))`,
REML. The residual variance is allowed to differ among chilling levels. The
variance term is tested against equal variances by likelihood ratio on ML refits
(`model_statistics.csv`). Estimated marginal means use Satterthwaite df.

**Final-budbreak model.** `glm(cbind(broken, not broken) ~ Geno * Chill)`,
quasi-binomial for long canes and binomial for cuttings, chosen from the Pearson
dispersion of the binomial fit (2.06; 1.15; 1.27). The genotype × chilling
interaction is tested by F test (quasi-binomial) or likelihood ratio (binomial).

**Complete separation.** A cell where no bud, or every bud, broke in all replicates
has no usable standard error (11 cells, all in the cuttings). Any pairwise comparison, or
comparison with 0 h, involving such a cell is replaced by **Fisher's exact test**
on the pooled 2 × 2 bud counts, Holm-adjusted within its family. These cells are
marked † and drawn without an error bar.

**Mean separation.** Tukey-adjusted pairwise comparisons of estimated marginal means
(`emmeans::pairs`), turned into compact letters with `multcompView`, then
**relabelled so 'a' is the letter group with the highest means, 'b' the next, and
so on** (function `letters_high_a`, the same ordering as `multcomp::cld`). Two families:

| Family | Used in | File |
|---|---|---|
| genotypes compared within each chilling level | Tables 2 and 3 | `emm_within_chill.csv` |
| chilling levels compared within each genotype | Figs. 3 and 4 | `emm_within_genotype.csv` |

**Chilling requirement.** Within each genotype, every chilling level is compared
with 0 h by **Dunnett comparisons** (`contrast(emm, "trt.vs.ctrl", ref = 1,
adjust = "mvt")`). The requirement is the interval ending at the **first chilling
level whose AUPC was significantly higher than at 0 h** (P < 0.05), starting at the
level before it → `chilling_requirement.csv` (rows with `used_in_paper = TRUE`).
The same rule applied to final budbreak is also saved, for reference only. Every
comparison and the test used is in `dunnett_vs_0h.csv`.

**30% operational estimate.** First chilling level at which observed final budbreak
(pooled bud counts) reached 30% → `operational_30pct.csv`.

**Table 4.** 2025–26 cuttings only: additive binomial model `Geno + Chill` (the
genotype × chilling interaction for final budbreak was not significant,
P = 0.12), with Tukey letters for each factor → `table4_main_effects.csv`.

### `R/04_tables.R` - Tables 1–4

Formats each cell as *mean letter* (AUPC to a whole number, final budbreak to one
decimal, both rounded half up - R's default `round()` rounds 374.5 to 374, the
paper prints 375), adds † to separated cells, and writes `tables/`.

## Step 2 - figures

```bash
python python/make_figures.py          # all five
python python/fig3_aupc.py             # or one at a time
```

Shared settings live in `python/style.py`: Inter, text #222222, grey axis lines
(#8a8a8a, 0.6 pt), light horizontal gridlines (#e3e3e3), the Okabe-Ito
colour-blind-safe palette, 600 dpi. Each figure script places its panels at the
pixel positions of the published figure, so the output has the same size and
layout.

### Fig. 1 - temperature and chill (`fig1_temperature_chill.py`)

![Fig1_temperature_and_chill](figures/Fig1_temperature_and_chill.png)

7.5 × 8 in. Two panels, (A) 2024–25 and (B) 2025–26, with a shared legend.

| Element | Data | Style |
|---|---|---|
| light band | 0–7.2 °C chilling window | #ebebeb |
| dark band | daily min–max temperature (`chill_daily.csv`) | #c8c8c8, 85% opacity |
| thin line | daily mean temperature, drawn at noon of each day | #333333, 0.8 pt |
| bold lines | hourly cumulative chill (`chill_hourly.csv`), rescaled so 0–1200 on the right axis spans −15 to 30 °C on the left | MW blue solid; YC vermillion dashed; MR bluish-green dotted; WK orange dash-dot |
| vertical lines | collection dates, labelled with MW chill at 08:00 | black, 1 pt |

The horizontal axis runs from the start of the first day to the end of the last,
with ticks at the collection dates.

### Fig. 2 - long-cane weekly budbreak (`fig2_longcane_progress.py`)

![Fig2_longcane_weekly_budbreak](figures/Fig2_longcane_weekly_budbreak.png)

9 × 5 in, 2 × 3 genotypes. One line per chilling duration (black, orange, sky blue,
bluish green, blue, vermillion for 0 → 840 h), points = means of six plants, bars =
±1 SE (`weekly_means.csv`). The vertical axis stops at 50% (the largest mean is
41.5%). Drawing code shared with Fig. 5 is in `progress.py`.

### Figs. 3 and 4 - response to chilling (`fig3_aupc.py`, `fig4_final_budbreak.py`, `dose.py`)

![Fig3_AUPC_by_chill](figures/Fig3_AUPC_by_chill.png)

![Fig4_final_budbreak_by_chill](figures/Fig4_final_budbreak_by_chill.png)

11 in wide; columns: genotypes. Fig. 3 (6.5 in tall) has three rows: (A) long
canes, (B) cuttings 2024–25, (C) cuttings 2025–26. Fig. 4 (4.44 in tall) has rows
A and B only: the genotype × chilling interaction for 2025–26 final budbreak was
not significant, so those main effects are given in Table 4 instead
(`n_rows=2` in `draw_dose_figure`).

* Points and bars: estimated marginal means ± 1 SE from `emm_within_genotype.csv`
  (AUPC for Fig. 3, final budbreak for Fig. 4). Chilling levels are **equally
  spaced** on the horizontal axis.
* Letters: Tukey comparisons of chilling levels within the genotype, 'a' highest,
  placed 3.1 pt above the top of the error bar, with a white halo. Where a label
  would overlap the one to its left it is lifted clear of it (`separate_labels`).
* † (Fig. 4): no bud, or every bud, broke in all replicates; no error bar.
* Shading (Fig. 3 only): the chilling-requirement interval from
  `chilling_requirement.csv`, blue at 19% opacity. Final budbreak was not used to
  estimate the requirement, so Fig. 4 has no shading.
* The vertical scale is common to all genotypes within a row; the limits are set
  at the top of `fig3_aupc.py` and `fig4_final_budbreak.py`.

### Fig. 5 - cutting weekly budbreak (`fig5_cutting_progress.py`)

![Fig5_cuttings_weekly_budbreak](figures/Fig5_cuttings_weekly_budbreak.png)

7.5 × 8.4 in. (A) 2024–25 above (B) 2025–26, each 2 × 3 genotypes with its own
legend; seven chilling levels (reddish purple added for the highest).

## Step 3 - check against the published chapter

```bash
python python/verify.py
```

* Compares every cell of `tables/` with the published tables in
  `tests/expected_tables/` and lists any cell that differs.
* Compares each figure with the published figure in `docs/published_figures/`
  (mean absolute grey-level difference; below 8 is a visual match - the remaining
  difference is anti-aliasing and the phase of the dashed lines) and writes overlays
  to `figures/compare/`: ink only in the published figure shows cyan, ink only in
  the new figure shows red, ink in both shows grey or black.

## Changing things

| To change … | Edit |
|---|---|
| genotypes, chilling levels, collection dates | `R/00_setup.R` (and the constants at the top of each figure script) |
| the variance structure of the AUPC model | `fit_aupc()` in `R/03_models.R` |
| quasi-binomial vs. binomial | `fit_final()` in `R/03_models.R` |
| the significance level for the chilling requirement | `first_above_zero()` in `R/03_models.R` |
| colours, fonts, line widths | `python/style.py`, `progress.py`, `dose.py` |
