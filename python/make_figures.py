"""
make_figures.py -- draw Figs. 1-5 of Chapter 1 from the files in results/.

Run from the repository root after `Rscript run_all.R`:
    python python/make_figures.py
The PNGs (600 dpi) are written to figures/.
"""
import fig1_temperature_chill
import fig2_longcane_progress
import fig3_cutting_progress
import fig4_aupc
import fig5_final_budbreak

if __name__ == "__main__":
    for fig in (fig1_temperature_chill, fig2_longcane_progress, fig3_cutting_progress,
                fig4_aupc, fig5_final_budbreak):
        fig.main()
