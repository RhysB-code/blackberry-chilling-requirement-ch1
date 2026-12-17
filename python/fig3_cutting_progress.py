"""
Fig. 3 -- Weekly budbreak of six blackberry genotypes during 42 d of forcing in
the field-cutting experiments of (A) 2024-25 and (B) 2025-26, by chill
accumulated at collection.

Data   results/weekly_means.csv  (written by R/01_data.R)
Layout two blocks, (A) 2024-25 above (B) 2025-26; each block is 2 rows x 3
       genotypes with its own chill legend. 7.5 x 8.4 in at 600 dpi
       (4500 x 5040 px). Points are means of six cuttings (n = 5 for 'Natchez' at
       191 h and 'Ouachita' at 414 h in 2024-25), bars one standard error.
"""
import pandas as pd

from style import *
from progress import progress_panel, chill_legend

W, H = 7.5, 8.4                                    # inches
PX_W, PX_H = 4500, 5040                            # pixels at 600 dpi
CHILL = {"Y1": [0, 66, 191, 295, 414, 529, 668],
         "Y2": [0, 216, 276, 379, 579, 646, 705]}

# Panel geometry in pixels (left edges, top and bottom of each row).
LEFT = [405, 1805, 3205]
PANEL_W = 1252
ROWS = {"Y1": [(299.5, 1013.5), (1283.5, 1996.5)],
        "Y2": [(2844.5, 3557.5), (3828.5, 4542.5)]}
HEADER_Y = {"Y1": 117, "Y2": 2670}            # baseline of "(A)  2024-25" etc.
LEGEND_Y = {"Y1": 2373, "Y2": 4918}          # centre of each legend row
HEADER = {"Y1": "(A)  2024\u201325", "Y2": "(B)  2025\u201326"}


def frac(x, y):
    """Pixel position -> figure fraction (y measured from the top)."""
    return x / PX_W, 1 - y / PX_H


def main():
    w = pd.read_csv(RESULTS / "weekly_means.csv")
    fig = plt.figure(figsize=(W, H))

    for code in ["Y1", "Y2"]:
        sub = w[w.experiment == EXPERIMENTS[code]]
        x0, y0 = frac(90, HEADER_Y[code])
        fig.text(x0, y0, HEADER[code], fontsize=13, fontweight="bold", va="baseline")
        for i, g in enumerate(GENO):
            r, c = divmod(i, 3)
            top, bot = ROWS[code][r]
            ax = fig.add_axes([LEFT[c] / PX_W, 1 - bot / PX_H, PANEL_W / PX_W,
                               (bot - top) / PX_H])
            progress_panel(ax, sub[sub.genotype == g], CHILL[code], CHILL_COLOURS,
                           ymax=100, xticks=[7, 14, 21, 28, 35, 42], xlim=(2, 46.05))
            ax.set_yticks([0, 25, 50, 75, 100])
            ax.tick_params(axis="y", labelsize=9.4)
            ax.set_title(GENO_TITLE[g], loc="left", fontsize=11, fontweight="bold", pad=3.04)
            if c == 0:
                ax.set_ylabel("Budbreak (%)", fontsize=10.5, labelpad=4.24)
            else:
                ax.tick_params(labelleft=False)
            if r == 1:
                ax.set_xlabel("Days of forcing", fontsize=11)
            else:
                ax.tick_params(labelbottom=False)
        chill_legend(fig, CHILL[code], CHILL_COLOURS, y=1 - LEGEND_Y[code] / PX_H,
                     fontsize=10, handlelength=1.975, handletextpad=0.8, columnspacing=1.09)
    save(fig, "Fig3_cuttings_weekly_budbreak")


if __name__ == "__main__":
    main()
