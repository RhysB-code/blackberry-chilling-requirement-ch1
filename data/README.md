# Raw data

Four files, used exactly as collected. Nothing in `data/raw/` is edited by the
code; every derived value is written to `results/`.

Budbreak is recorded as a **proportion** of the buds on the unit (0-1). The
analysis converts it to percent and recovers the number of buds broken as
`round(proportion x total buds)`.

Genotype codes: `A-2491T`, `Natchez`, `Navaho`, `Ouachita`, `Ponca`
(Sweet-Ark® 'Ponca'), `Von`.

---

## `longcane_raw.csv` - long-cane (potted whole-plant) experiment

216 rows: 6 genotypes × 6 chilling durations × 6 plants. One row per plant.

| Column | Meaning |
|---|---|
| `Genotype` | genotype code |
| `Treatment` | chilling duration code: 0, 1, 2, 3, 4, 5 = 0, 168, 336, 504, 672, 840 h in walk-in coolers (darkness, 1.1-6.4 °C) |
| `Rep` | plant number within genotype × treatment (1-6) |
| `Day` | recorded in the field book; not used in this analysis |
| `Total_Buds` | viable buds on the plant after pruning |
| `7Day_Potted_Budbreak` … `70Day_Potted_Budbreak` | proportion of buds broken after 7, 14, … 70 d of greenhouse forcing |
| floral-lateral and open-flower columns | recorded but not analysed in Chapter I |

Unchilled plants went to the greenhouse on 25 Nov 2024; the other groups left the
coolers weekly on 2, 9, 16, 23 and 30 Dec 2024. Greenhouse 18.3-25.6 °C.

## `cuttings_2024-25_raw.csv` and `cuttings_2025-26_raw.csv` - field-cutting experiments

252 rows each: 6 genotypes × 7 collection dates × 6 cuttings. One row per
six-node dormant stem cutting.

| Column | Meaning |
|---|---|
| `Complement ID` | genotype code |
| `Treatment` | collection code 0-6 (see table below) |
| `Rep` | cutting number within genotype × collection (1-6) |
| `Total Buds` | buds on the cutting; blank = cutting not recovered (2 rows in 2024-25: 'Natchez' collection 2, 'Ouachita' collection 4) |
| `7Day_Complement_Budbreak` … `42Day_Complement_Budbreak` | proportion of buds broken after 7, 14, … 42 d of forcing on a mist bench (18.3-25.6 °C, 12-h photoperiod). The 35-day column is spelled `35Day_Day_Complement_Budbreak` in the original file |
| floral-lateral and open-flower columns | recorded but not analysed in Chapter I |

| Treatment | 2024-25 date | MW chill (h) | 2025-26 date | MW chill (h) |
|---|---|---|---|---|
| 0 | 25 Nov 2024 | 0 | 24 Nov 2025 | 0 |
| 1 | 9 Dec 2024 | 66 | 15 Dec 2025 | 216 |
| 2 | 23 Dec 2024 | 191 | 29 Dec 2025 | 276 |
| 3 | 6 Jan 2025 | 295 | 12 Jan 2026 | 379 |
| 4 | 20 Jan 2025 | 414 | 3 Feb 2026 | 579 |
| 5 | 3 Feb 2025 | 529 | 16 Feb 2026 | 646 |
| 6 | 17 Feb 2025 | 668 | 2 Mar 2026 | 705 |

MW = Modified Weinberger chill at 0800 HR on the collection date (see below).

## `chill_map_hourly_2024-26.xlsx` - field temperatures and chill models

Hourly air temperature at the UADA Fruit Research Station, Clarksville, AR
(Observant C3+ telemetry module), 10 Nov to 1 Mar (2024-25) and 10 Nov to
2 Mar (2025-26). Sheet **`Y1&2 Multi-Model`**; data start on row 4.

| Columns | Season | Contents |
|---|---|---|
| A | 2024-25 | date-time |
| B, C | 2024-25 | temperature (°F, °C) |
| F | 2024-25 | Modified Weinberger: cumulative hours from 0 to 7.2 °C, from the first hour ≤ −2.2 °C (0100 HR 3 Dec 2024) |
| G | 2024-25 | Yazzetti and Clark: cumulative hours < 7 °C from the same start |
| H | 2024-25 | Modified Richardson: cumulative Utah chill units (Richardson et al. 1974 weights: ≤1.4 °C 0; 1.5-2.4 °C 0.5; 2.5-9.1 °C 1; 9.2-12.4 °C 0.5; 12.5-15.9 °C 0; 16-18 °C −0.5; >18 °C −1), from the day after maximum negative accumulation (20 Nov 2024; 22 Nov 2025) |
| I | 2024-25 | Warmund and Krumme: cumulative weighted units from the same start as Modified Weinberger (0-9.1 °C 1; 9.2-12.4 °C 0.5; 12.5-15.9 °C 0; 16-18 °C −0.5; >18 °C −1; below 0 °C 0) |
| K, L, M | 2025-26 | date-time, °F, °C |
| U, R, S, T | 2025-26 | Modified Weinberger (from 0500 HR 30 Nov 2025), Yazzetti and Clark, Modified Richardson, Warmund and Krumme |

Columns D, E, N-Q hold intermediate and earlier versions of the calculations and
are not used. The sheets `Models` and `Collection Dates` document the model
definitions and the collection dates.

`R/02_chill.R` recomputes the Modified Weinberger and Yazzetti and Clark columns
from the hourly temperatures and stops if they disagree with the workbook.
