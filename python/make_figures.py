"""
make_figures.py -- draw Figs. 1-5 of Chapter 1 from the files in results/.

Run from the repository root after `Rscript run_all.R`:
    python python/make_figures.py
The PNGs (600 dpi) are written to figures/, and 1600-px-wide previews
for the README are written to docs/img/.
"""
from pathlib import Path

from PIL import Image

import fig1_temperature_chill
import fig2_longcane_progress
import fig3_aupc
import fig4_final_budbreak
import fig5_cutting_progress

if __name__ == "__main__":
    for fig in (fig1_temperature_chill, fig2_longcane_progress, fig3_aupc,
                fig4_final_budbreak, fig5_cutting_progress):
        fig.main()

    # README previews: each figure scaled to 1600 px wide
    root = Path(__file__).resolve().parent.parent
    (root / "docs/img").mkdir(parents=True, exist_ok=True)
    for png in sorted((root / "figures").glob("*.png")):
        im = Image.open(png).convert("RGB")
        w = 1600
        h = round(im.height * w / im.width)
        im.resize((w, h), Image.LANCZOS).save(root / "docs/img" / f"{png.stem}_preview.png")
    print("  wrote README previews to docs/img/")
