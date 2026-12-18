"""
progress.py -- drawing helpers shared by Fig. 2 (long canes) and Fig. 5 (cuttings):
weekly budbreak progress curves, one line per chilling level, and the one-row
'Chill (h):' legend beneath them.
"""
from matplotlib.lines import Line2D

LINE_W = 1.8          # line width (pt)
MARKER = 5.0          # marker diameter (pt); white edge so overlapping points separate


def progress_panel(ax, sub, chills, colours, ymax, xticks, xlim):
    """Draw one genotype's panel.

    sub      rows of results/weekly_means.csv for this genotype
    chills   chilling levels (h), lowest first
    colours  one colour per chilling level
    Points are means; bars are one standard error. Error bars are drawn first,
    thinner and slightly transparent, so the lines sit on top of them.
    """
    for ch, col in zip(chills, colours):
        s = sub[sub.chill_h == ch].sort_values("day")
        ax.errorbar(s.day, s["mean"], yerr=s.se, fmt="none", ecolor=col,
                    elinewidth=0.8, capsize=2, capthick=0.8, alpha=0.85, zorder=2)
        ax.plot(s.day, s["mean"], "-o", color=col, lw=LINE_W, ms=MARKER,
                mec="white", mew=0.7, zorder=3)
    ax.set_ylim(0, ymax)
    ax.set_xlim(*xlim)
    ax.set_xticks(list(xticks))
    ax.tick_params(labelsize=9)


def chill_legend(fig, chills, colours, y, fontsize, handlelength,
                 handletextpad, columnspacing):
    """One-row legend centred under the panels: 'Chill (h):' then one entry per level.

    'Chill (h):' is the label of an invisible first entry, which keeps it on the
    same line as the entries (a matplotlib legend title would sit above them).
    """
    blank = Line2D([], [], color="none")
    handles = [blank] + [Line2D([], [], color=c, lw=LINE_W, marker="o", ms=MARKER * 1.24,
                                mec="white", mew=0.7) for c in colours]
    labels = ["Chill (h):"] + [str(c) for c in chills]
    fig.legend(handles, labels, loc="center", bbox_to_anchor=(0.5, y),
               ncol=len(labels), fontsize=fontsize, handlelength=handlelength,
               handletextpad=handletextpad, columnspacing=columnspacing)
