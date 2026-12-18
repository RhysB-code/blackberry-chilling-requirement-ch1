"""
dose.py -- the chilling-response figure shared by Fig. 3 (AUPC) and Fig. 4
(final budbreak).

Rows    (A) long canes, (B) cuttings 2024-25, (C) cuttings 2025-26 (Fig. 3);
        Fig. 4 draws only rows A and B, because the genotype x chilling
        interaction for 2025-26 final budbreak was not significant
Columns the six genotypes
Each panel: estimated marginal means +- one SE against chilling level, with the
chilling levels EQUALLY SPACED on the horizontal axis (they are not equal
intervals of chill). Letters above each point compare chilling levels within
that genotype (Tukey, P < 0.05, 'a' = highest; from R/03_models.R). A shaded
band marks the chilling-requirement interval (Fig. 3 only).

All positions are given in pixels of the 6600 x 3900 px three-row image
(11 x 6.5 in at 600 dpi) and converted to figure fractions. The two-row version
is the same layout with the bottom row (1236 px) removed.
"""
import pandas as pd
from matplotlib import patheffects

from style import *

W, H = 11.0, 6.5
PX_W, PX_H = 6600, 3900
BLUE = OI["blue"]

CHILL = {"LONGCANE": [0, 168, 336, 504, 672, 840],
         "Y1": [0, 66, 191, 295, 414, 529, 668],
         "Y2": [0, 216, 276, 379, 579, 646, 705]}
ROW_EXP = ["LONGCANE", "Y1", "Y2"]
ROW_HEADER = ["(A)  Long canes (chill applied artificially)",
              "(B)  Cuttings, 2024\u201325",
              "(C)  Cuttings, 2025\u201326"]

# Panel geometry (pixels): column left edges, panel width, row top/bottom.
COL_LEFT = [409.5 + 1047.65 * i for i in range(6)]
PANEL_W = 918.5
ROW_TOPBOT = [(291, 979), (1527, 2215), (2763, 3452)]
HEADER_BASELINE = [82, 1318, 2554]            # "(A) ..." row headers


ROW_STEP = 1236                               # pixels from one row to the next


def frac_rect(left, top, width, bottom, px_h=PX_H):
    return [left / PX_W, 1 - bottom / px_h, width / PX_W, (bottom - top) / px_h]


def separate_labels(fig, texts, gap_px=20, pad_px=4):
    """Lift a letter label that would overlap the label to its left.

    Labels are checked left to right; when one overlaps a label already placed,
    it is raised only as far as needed, so that its bottom sits gap_px pixels
    (at 600 dpi) above that label's top. Boxes are widened by pad_px on each
    side so that labels that merely touch are also separated.
    """
    renderer = fig.canvas.get_renderer()
    scale = fig.dpi / 600.0                     # gap is specified at 600 dpi
    placed = []
    for t in texts:
        bb = t.get_window_extent(renderer).expanded(1, 1)
        for other in placed:
            wide = bb.from_extents(bb.x0 - pad_px * scale, bb.y0, bb.x1 + pad_px * scale, bb.y1)
            if wide.overlaps(other):
                lift = other.y1 + gap_px * scale - bb.y0
                x0, y0 = t.xyann
                t.xyann = (x0, y0 + lift * 72.0 / fig.dpi)    # pixels -> points
                bb = t.get_window_extent(renderer)
        placed.append(bb)


def draw_dose_figure(response, ylabel, ylims, yticks, shade, name, n_rows=3):
    """Draw Fig. 3 or Fig. 4.

    response  "AUPC" or "FINAL" (column 'response' in emm_within_genotype.csv)
    ylims     y-axis limits for each row; the vertical scale is common to all
              genotypes within a row (rows B and C also share one scale)
    yticks    tick values for each row
    shade     True to shade the chilling-requirement interval (AUPC only)
    n_rows    3 for all experiments, 2 to leave out the 2025-26 cuttings
    """
    px_h = PX_H - ROW_STEP * (3 - n_rows)    # figure height in pixels
    emm = pd.read_csv(RESULTS / "emm_within_genotype.csv")
    cr = pd.read_csv(RESULTS / "chilling_requirement.csv")

    fig = plt.figure(figsize=(W, px_h / 600))
    halo = [patheffects.withStroke(linewidth=3, foreground="white")]

    for r, code in enumerate(ROW_EXP[:n_rows]):
        fig.text(417 / PX_W - 0.0012, 1 - HEADER_BASELINE[r] / px_h, ROW_HEADER[r],
                 fontsize=11.5, fontweight="bold", va="baseline")
        levels = CHILL[code]
        x = list(range(len(levels)))                # equally spaced positions
        top, bot = ROW_TOPBOT[r]
        for c, g in enumerate(GENO):
            ax = fig.add_axes(frac_rect(COL_LEFT[c], top, PANEL_W, bot, px_h))
            e = emm[(emm.experiment == EXPERIMENTS[code]) & (emm.response == response)
                    & (emm.genotype == g)].set_index("chill_h").loc[levels]

            # chilling-requirement interval: between the two chilling levels
            if shade:
                k = cr[(cr.experiment == EXPERIMENTS[code]) & (cr.response == response)
                       & (cr.genotype == g)].iloc[0]
                if pd.notna(k.cr_lower_h):
                    ax.axvspan(levels.index(int(k.cr_lower_h)),
                               levels.index(int(k.cr_upper_h)),
                               color=BLUE, alpha=0.19, lw=0, zorder=1)

            se = e.se.fillna(0).values          # separated cells: no error bar
            ax.errorbar(x, e.emm, yerr=e.se.values, fmt="none", ecolor=BLUE,
                        elinewidth=1.05, capsize=0, zorder=3)
            ax.plot(x, e.emm, "-o", color=BLUE, lw=1.25, ms=4.8, mec="white",
                    mew=0.8, zorder=4)

            # letters (with a dagger for separated cells) above each mean + SE
            lab = [l + ("\u2020" if s else "") for l, s in zip(e.letter, e.separated)]
            texts = [ax.annotate(t, (xi, yi), xytext=(0, 3.1), textcoords="offset points",
                                 ha="center", va="bottom", fontsize=8.5, zorder=5,
                                 path_effects=halo, annotation_clip=False)
                     for xi, yi, t in zip(x, e.emm.values + se, lab)]

            ax.set_xlim(-0.6, len(levels) - 0.4)
            ax.set_xticks(x)
            ax.set_xticklabels([str(v) for v in levels], rotation=90, fontsize=9.5)
            ax.set_ylim(*ylims[r])
            ax.set_yticks(yticks[r])
            ax.tick_params(axis="y", labelsize=9.5)
            ax.tick_params(axis="x", length=2.5, pad=1.5)
            ax.set_title(GENO_TITLE[g], loc="left", fontsize=10.5, fontweight="bold", pad=2.8)
            separate_labels(fig, texts)            # after the axis limits are final
            if c == 0:
                ax.set_ylabel(ylabel, fontsize=10.5)
            else:
                ax.tick_params(labelleft=False)

    fig.text(3498 / PX_W, 1 - (px_h - 20) / px_h, "Accumulated chill (h)", fontsize=11,
             ha="center", va="baseline")
    save(fig, name)
