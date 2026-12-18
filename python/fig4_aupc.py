"""
Fig. 4 -- Budbreak area under the progress curve (AUPC) of six blackberry
genotypes in (A) the long-cane experiment, (B) the 2024-25 and (C) the 2025-26
field-cutting experiments, by chilling.

Data   results/emm_within_genotype.csv   estimated marginal means, SEs and
                                         Tukey letters (GLS model, R/03_models.R)
       results/chilling_requirement.csv  shaded interval: from the chilling level
                                         before the first level whose AUPC was
                                         significantly above 0 h (Dunnett,
                                         P < 0.05) up to that level
"""
from dose import draw_dose_figure

# Vertical axis limits as published (AUPC). Row (A) long canes; rows (B)
# and (C) cuttings share one scale.
YLIMS = [(-122.6, 2554.5), (-252, 4710), (-252, 4710)]
YTICKS = [range(0, 2001, 500), range(0, 4001, 1000), range(0, 4001, 1000)]

def main():
    draw_dose_figure("AUPC", "AUPC", YLIMS, YTICKS, shade=True, name="Fig4_AUPC_by_chill")


if __name__ == "__main__":
    main()
