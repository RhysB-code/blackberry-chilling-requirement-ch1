"""
Fig. 1 -- Air temperature and chill accumulation at the UADA Fruit Research
Station, Clarksville, AR, in (A) 2024-25 and (B) 2025-26.

Data   results/chill_daily.csv       daily mean / min / max air temperature
       results/chill_hourly.csv      hourly cumulative chill under four models
       results/collection_chill.csv  collection dates and Modified Weinberger chill
                                     at 0800 HR on each date (written by R/02_chill.R)
Layout two panels, 7.5 x 8 in at 600 dpi (4500 x 4800 px), shared legend below.
  left axis   air temperature (deg C): thin dark line = daily mean, dark grey band =
              daily minimum-maximum range, light band = 0 to 7.2 C chilling window
  right axis  cumulative chill (h, or Utah chill units for Modified Richardson)
  vertical lines  cutting collection dates, labelled with Modified Weinberger chill
"""
import pandas as pd
import matplotlib.dates as mdates
from matplotlib.lines import Line2D
from matplotlib.patches import Patch

from style import *

W, H = 7.5, 8.0
PX_W, PX_H = 4500, 4800

# Temperature axis (left) and chill axis (right) are drawn on one set of axes:
# chill is rescaled so that 0-1200 on the right spans -15 to 30 C on the left.
T_LO, T_HI = -15, 30
C_MAX = 1200
def chill_to_temp(c):
    return T_LO + c * (T_HI - T_LO) / C_MAX

# The four chill models: colour (Okabe-Ito), line style and width (pt).
MODELS = [
    ("MW", "Modified Weinberger (h)",     OI["blue"],       "-",              3.0),
    ("YC", "Yazzetti and Clark (h)",      OI["vermillion"], (0, (4.0, 2.2)),  2.4),
    ("MR", "Modified Richardson (units)", OI["bluegreen"],  (0, (0.9, 1.6)),  2.6),
    ("WK", "Warmund and Krumme (units)",      OI["orange"],     (0, (4.0, 1.6, 1.0, 1.6)), 2.4),
]
WINDOW = "#ebebeb"       # 0-7.2 C chilling window
RANGE = "#c8c8c8"        # daily minimum-maximum band (drawn at 85% opacity)
MEAN = "#333333"         # daily mean temperature
ZERO = "#777777"         # 0 C reference line

# Panel geometry in pixels of the 4500 x 4800 image.
AX_LEFT, AX_RIGHT = 518, 3983
ROWS = [(288, 1905), (2391, 4006)]
TITLES = ["Season 1 (2024\u201325)", "Season 2 (2025\u201326)"]


def panel(ax, day, hourly, coll):
    """Draw one season: daily temperature (at noon of each day), hourly chill."""
    # each day's values are drawn at noon of that day
    d = pd.to_datetime(day.date) + pd.Timedelta(hours=12)
    ax.axhspan(0, 7.2, color=WINDOW, lw=0, zorder=0)
    ax.fill_between(d, day.t_min, day.t_max, color=RANGE, alpha=0.85, lw=0, zorder=1)
    ax.axhline(0, color=ZERO, lw=0.6, zorder=1.5)
    ax.plot(d, day.t_mean, color=MEAN, lw=0.8, zorder=2)

    # collection dates: a vertical line each, labelled with the MW chill
    cd = pd.to_datetime(coll.date)
    for x, h in zip(cd, coll.MW):
        ax.axvline(x, color="black", lw=1.0, zorder=3)
        ax.annotate(f"{h:g} h", (x, T_HI), xytext=(-2.2, -2.8), textcoords="offset points",
                    ha="right", va="top", fontsize=10, zorder=6)

    # chill models, hourly, rescaled onto the temperature axis
    t = pd.to_datetime(hourly.datetime)
    for key, label, col, ls, lw in MODELS:
        ax.plot(t, chill_to_temp(hourly[key]), color=col, ls=ls, lw=lw, zorder=4,
                solid_capstyle="butt", dash_capstyle="butt")

    # the axis runs from the start of the first day to the end of the last day
    ax.set_xlim(d.min() - pd.Timedelta(hours=12), d.max() + pd.Timedelta(hours=12))
    ax.set_ylim(T_LO, T_HI)
    ax.set_yticks(range(T_LO, T_HI + 1, 5))
    ax.set_xticks(cd)
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%-d %b"))
    ax.set_ylabel("Air temperature (\u00b0C)", fontsize=12)
    ax.set_xlabel("Collection date", fontsize=10.5, labelpad=3.1)

    # right-hand chill axis
    right = ax.secondary_yaxis("right", functions=(lambda t: (t - T_LO) * C_MAX / (T_HI - T_LO),
                                                   chill_to_temp))
    right.set_yticks(range(0, C_MAX + 1, 200))
    right.set_ylabel("Cumulative chill (h or chill units)", fontsize=12)
    right.tick_params(labelsize=10.5, width=0.75, length=3.5, color=INK)
    right.spines["right"].set_linewidth(0.75)
    right.spines["right"].set_color("black")


def main():
    daily = pd.read_csv(RESULTS / "chill_daily.csv")
    hourly = pd.read_csv(RESULTS / "chill_hourly.csv")
    coll = pd.read_csv(RESULTS / "collection_chill.csv")
    fig = plt.figure(figsize=(W, H))

    for i, season in enumerate(["Y1", "Y2"]):
        top, bot = ROWS[i]
        ax = fig.add_axes([AX_LEFT / PX_W, 1 - bot / PX_H, (AX_RIGHT - AX_LEFT) / PX_W,
                           (bot - top) / PX_H])
        # this figure uses black axes, no gridlines
        ax.grid(False)
        for s in ("left", "bottom"):
            ax.spines[s].set_color("black")
            ax.spines[s].set_linewidth(0.75)
        ax.tick_params(labelsize=10.5, width=0.75, length=3.5, color=INK)
        panel(ax, daily[daily.season == season], hourly[hourly.season == season],
              coll[coll.season == season])
        ax.set_title(TITLES[i], fontsize=13, pad=6)
        fig.text(118 / PX_W, 1 - (top - 161) / PX_H, "AB"[i], fontsize=18,
                 fontweight="bold", va="baseline")

    # shared legend: lines in two columns, bands in a third
    handles = [Line2D([], [], color=MEAN, lw=0.8)]
    labels = ["Daily mean air temperature (left axis)"]
    for key, label, col, ls, lw in MODELS:
        handles.append(Line2D([], [], color=col, ls=ls, lw=lw))
        labels.append(label)
    handles += [Patch(color=WINDOW, lw=0), Patch(color=RANGE, alpha=0.85, lw=0)]
    labels += ["Effective chilling window (0\u20137.2 \u00b0C)", "Daily minimum\u2013maximum range"]
    fig.legend(handles, labels, loc="lower center", bbox_to_anchor=(0.5, 0.0),
               ncol=3, fontsize=9.2, handlelength=2.2, handletextpad=0.45,
               columnspacing=0.55, labelspacing=0.54, frameon=False)
    save(fig, "Fig1_temperature_and_chill")


if __name__ == "__main__":
    main()
