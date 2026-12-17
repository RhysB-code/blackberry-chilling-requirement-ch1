"""
Fig. 2 -- Weekly budbreak of six blackberry genotypes during 70 d of forcing in
the long-cane experiment, by chilling duration.

Data   results/weekly_means.csv  (mean and SE of percent budbreak at each weekly
       score; written by R/01_data.R)
Layout 2 rows x 3 genotypes; 9 x 5 in at 600 dpi (5400 x 3000 px).
       One line per chilling duration, coloured by duration (Okabe-Ito).
       Points are means of six plants, bars one standard error. The vertical
       axis stops at 50% because no genotype x chilling combination exceeded 41.5%.
"""
import pandas as pd

from style import *
from progress import progress_panel, chill_legend

W, H = 9.0, 5.0                                   # inches
CHILL = [0, 168, 336, 504, 672, 840]              # h of cooler chilling


def main():
    w = pd.read_csv(RESULTS / "weekly_means.csv")
    w = w[w.experiment == EXPERIMENTS["LONGCANE"]]

    fig = plt.figure(figsize=(W, H))
    # Panel positions, in pixels of the 5400 x 3000 image, converted to figure
    # fractions: three columns, two rows.
    left = [351 / 5400, 2078 / 5400, 3804 / 5400]
    bottom = [1 - 1133 / 3000, 1 - 2431 / 3000]
    width, height = 1544 / 5400, 983.5 / 3000

    for i, g in enumerate(GENO):
        r, c = divmod(i, 3)
        ax = fig.add_axes([left[c], bottom[r], width, height])
        progress_panel(ax, w[w.genotype == g], CHILL, CHILL_COLOURS[:6], ymax=50,
                       xticks=range(0, 71, 14), xlim=(0, 72))
        ax.set_yticks(range(0, 51, 10))
        ax.set_title(GENO_TITLE[g], loc="left", fontsize=11.5, fontweight="bold", pad=4)
        if c == 0:
            ax.set_ylabel("Budbreak (%)", fontsize=11, labelpad=4.7)
        else:
            ax.tick_params(labelleft=False)          # shared y axis
        if r == 1:
            ax.set_xlabel("Days of forcing", fontsize=11)
        else:
            ax.tick_params(labelbottom=False)        # shared x axis

    chill_legend(fig, CHILL, CHILL_COLOURS[:6], y=1 - 2883 / 3000, fontsize=10.5,
                 handlelength=2.17, handletextpad=0.8, columnspacing=1.4)
    save(fig, "Fig2_longcane_weekly_budbreak")


if __name__ == "__main__":
    main()
