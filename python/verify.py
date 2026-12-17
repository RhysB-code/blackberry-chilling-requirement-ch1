"""
verify.py -- check that a fresh run reproduces the published chapter.

  1. Tables: every cell of tables/Table*.csv must equal the published values in
     tests/expected_tables/ (copied from the thesis chapter, Tables 1-4).
  2. Figures: each figures/FigN_*.png is compared pixel by pixel with the
     published figure in docs/published_figures/. The mean absolute difference
     (0-255 grey levels) is reported, and an overlay is written to
     figures/compare/: ink only in the published figure shows cyan, ink only in
     this run shows red, and ink in both shows grey/black.

Run from the repository root:  python python/verify.py
"""
import sys
from pathlib import Path

import numpy as np
import pandas as pd
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ok = True

print("Tables")
for exp in sorted((ROOT / "tests" / "expected_tables").glob("*.csv")):
    new = ROOT / "tables" / exp.name
    a = pd.read_csv(exp, dtype=str, keep_default_na=False)
    b = pd.read_csv(new, dtype=str, keep_default_na=False)
    same = a.shape == b.shape and (a.values == b.values).all()
    ok &= same
    print(f"  {'OK  ' if same else 'DIFF'} {exp.name}")
    if not same and a.shape == b.shape:
        for (i, j) in zip(*np.where(a.values != b.values)):
            print(f"       row {i + 1}, column '{a.columns[j]}': published {a.iat[i, j]!r}, now {b.iat[i, j]!r}")

print("Figures (mean absolute pixel difference vs published; < 8 is a visual match)")
out = ROOT / "figures" / "compare"
out.mkdir(exist_ok=True)
for pub in sorted((ROOT / "docs" / "published_figures").glob("*.png")):
    new = ROOT / "figures" / pub.name
    A = np.asarray(Image.open(pub).convert("L"), dtype=float)
    B = np.asarray(Image.open(new).convert("L"), dtype=float)
    if A.shape != B.shape:
        print(f"  DIFF {pub.name}: size {B.shape[::-1]} differs from published {A.shape[::-1]}")
        ok = False
        continue
    d = np.abs(A - B).mean()
    ok &= d < 8
    Image.fromarray(np.stack([A, B, B], 2).astype("uint8")).save(out / pub.name)
    print(f"  {'OK  ' if d < 8 else 'DIFF'} {pub.name}: {d:.1f}")

print("\nAll checks passed." if ok else "\nSome checks failed (see above).")
sys.exit(0 if ok else 1)
