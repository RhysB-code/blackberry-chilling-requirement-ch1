"""
Fig. 4 -- Final percent budbreak of six blackberry genotypes in (A) the long-cane
experiment and (B) the 2024-25 field-cutting experiment, by chilling. The
2025-26 cuttings are left out because the genotype x chilling interaction for
final budbreak was not significant that season (main effects are in Table 4).

Data   results/emm_within_genotype.csv  estimated marginal means, SEs and Tukey
                                        letters (binomial / quasi-binomial GLM,
                                        R/03_models.R)
A dagger marks a genotype x chilling cell where no bud, or every bud, broke in
all replicates; comparisons involving it used Fisher's exact test (Holm), and no
error bar is drawn. Final budbreak was not used to estimate chilling
requirement, so no interval is shaded.
"""
from dose import draw_dose_figure

YLIMS = [(-2.57, 64.2), (-5.95, 128.2)]
YTICKS = [range(0, 51, 10), range(0, 101, 25)]

def main():
    draw_dose_figure("FINAL", "Final budbreak (%)", YLIMS, YTICKS, shade=False,
                     name="Fig4_final_budbreak_by_chill", n_rows=2)


if __name__ == "__main__":
    main()
