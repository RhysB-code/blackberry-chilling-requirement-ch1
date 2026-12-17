"""
style.py -- shared appearance for every figure in Chapter 1.

All five figures use the same matplotlib settings, so they are set once here:
  * Inter typeface (https://rsms.me/inter/), dark-grey text (#222222)
  * thin grey axis lines, light horizontal gridlines, short dark tick marks
  * the Okabe-Ito colour-blind-safe palette (Okabe and Ito 2008)
  * 600 dpi PNG output at the exact page sizes used in the paper

Import it at the top of each figure script:  from style import *
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")                     # draw to files, no screen needed
import matplotlib.pyplot as plt
from matplotlib import font_manager

# ---- paths ---------------------------------------------------------------
ROOT = Path(__file__).resolve().parents[1]          # repository root
RESULTS = ROOT / "results"                          # written by run_all.R
FIGURES = ROOT / "figures"                          # PNGs are written here
FIGURES.mkdir(exist_ok=True)

# ---- typeface --------------------------------------------------------------
# The paper's figures are set in Inter. If Inter is not installed the figures
# still draw, in DejaVu Sans, but text widths (and so the look) will differ.
# Install Inter from https://github.com/rsms/inter/releases (or
# `sudo apt install fonts-inter` on Debian/Ubuntu) and delete matplotlib's font
# cache (python -c "import matplotlib; print(matplotlib.get_cachedir())").
FONT = "Inter"
if not any(f.name == FONT for f in font_manager.fontManager.ttflist):
    print("WARNING: the Inter font is not installed; falling back to DejaVu Sans.")
    FONT = "DejaVu Sans"

INK = "#222222"        # all text and tick marks
SPINE = "#8a8a8a"      # axis lines
GRID = "#e3e3e3"       # horizontal gridlines

plt.rcParams.update({
    "font.family": FONT,
    "font.size": 10,
    "text.color": INK,
    "axes.labelcolor": INK,
    "axes.edgecolor": SPINE,
    "axes.linewidth": 0.6,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "axes.grid.axis": "y",
    "grid.color": GRID,
    "grid.linewidth": 0.5,
    "axes.axisbelow": True,
    "xtick.color": INK,
    "ytick.color": INK,
    "xtick.major.width": 0.6,
    "ytick.major.width": 0.6,
    "xtick.major.size": 3,
    "ytick.major.size": 3,
    "legend.frameon": False,
    "savefig.dpi": 600,
    "figure.dpi": 100,
    "pdf.fonttype": 42,                 # editable text if saved as PDF
})

# ---- colours -----------------------------------------------------------------
# Okabe-Ito palette: distinguishable under the common forms of colour blindness.
OI = {
    "black": "#000000", "orange": "#E69F00", "skyblue": "#56B4E9",
    "bluegreen": "#009E73", "yellow": "#F0E442", "blue": "#0072B2",
    "vermillion": "#D55E00", "purple": "#CC79A7",
}
# One colour per chilling level, lowest to highest (Figs. 2 and 3).
CHILL_COLOURS = [OI["black"], OI["orange"], OI["skyblue"], OI["bluegreen"],
                 OI["blue"], OI["vermillion"], OI["purple"]]

# ---- labels --------------------------------------------------------------------
GENO = ["A-2491T", "Natchez", "Navaho", "Ouachita", "Ponca", "Von"]
# Panel titles: cultivar names in single curly quotes; 'Ponca' with its trade name.
GENO_TITLE = {
    "A-2491T": "A-2491T",
    "Natchez": "\u2018Natchez\u2019",
    "Navaho": "\u2018Navaho\u2019",
    "Ouachita": "\u2018Ouachita\u2019",
    "Ponca": "Sweet-Ark\u00ae \u2018Ponca\u2019",
    "Von": "\u2018Von\u2019",
}
EXPERIMENTS = {
    "LONGCANE": "Long-cane",
    "Y1": "Field cuttings 2024-25",
    "Y2": "Field cuttings 2025-26",
}


def save(fig, name):
    """Write a figure to figures/<name>.png at 600 dpi on a white background."""
    path = FIGURES / f"{name}.png"
    fig.savefig(path, dpi=600, facecolor="white")
    plt.close(fig)
    print(f"  wrote {path.relative_to(ROOT)}")
