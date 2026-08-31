# Findings: Nepal Floods & Climate Trend Analysis

**Data**: OWID CO2/GHG dataset (public, no auth) + hand-compiled Nepal disaster
events table sourced from Wikipedia, USGS, CARE, CNN, Nepal DRR Portal, and a
2015 peer-reviewed disaster-risk paper (Arcos Gonzalez et al., via EM-DAT).
EM-DAT itself requires a registered login for bulk export, so historical
pre-2024 events were compiled manually from cited secondary sources instead —
flagged in `source` column per row. Deaths/damage fields are blank where no
source reported a figure; nothing was estimated or invented.

## Q1: Is flood/landslide frequency in Nepal rising?

| Decade | Events recorded |
|---|---|
| 1970s | 1 |
| 1980s | 3 |
| 1990s | 1 |
| 2010s | 1 |
| 2020s | 4 (through Aug 2026) |

The 2020s already lead all prior decades in event count, with 4 years still
left to run. Caveat: earlier decades are almost certainly undercounted — the
Nepal DRR Portal only names a handful of "major" floods per era, while 2024–26
have wall-to-wall international news coverage. This is a data-density problem,
not proof of frequency increase on its own.

## Q2: Deadliest events on record

| Event | Year | Deaths | Missing |
|---|---|---|---|
| 2026 Langtang Glacier Collapse Flood | 2026 | 903 | 4,247 |
| 2024 Nepal Monsoon Floods (Sept) | 2024 | 224 | 28 |
| 1996 Sun Koshi Valley Flood/Landslide | 1996 | 54 | — |
| 2025 Rasuwagadhi Flash Flood | 2025 | 8 | — |

The 2026 event is **75.9% of all recorded deaths** across every event in this
dataset combined, and roughly **4x deadlier** than the previous worst (2024).
It's also structurally different — triggered by a glacier collapse, not
monsoon rainfall, which is why the region's flash-flood early warning system
(tuned for monsoon-driven water level rises) failed to catch it in time.

## Q3: Climate trend context

| Decade | Avg world temp change from GHG (°C) | Nepal disaster events | Deaths |
|---|---|---|---|
| 1960s | 0.575 | 0 | — |
| 1970s | 0.726 | 1 | — |
| 1980s | 0.891 | 3 | — |
| 1990s | 1.059 | 1 | 54 |
| 2000s | 1.239 | 0 | — |
| 2010s | 1.454 | 1 | — |
| 2020s | 1.629 | 4 | 1,135 |

World temperature change attributable to GHG emissions has risen steadily
every decade — no surprise. Nepal's disaster event count and death toll,
however, do **not** move in a clean line with it (2000s has zero recorded
events despite temp change rising). The 2020s spike in both event count and
deaths is real and dataset-worst, but with only 10 events total, this is too
small a sample to claim statistical correlation — it's suggestive, not proof.

## Q4: Nepal's climate irony

| Year | Nepal CO2/capita | Nepal share of global CO2 | India share | China share |
|---|---|---|---|---|
| 1990 | 0.037 t | 0.003% | 2.543% | 10.925% |
| 2023 | 0.618 t | 0.048% | 8.040% | 31.953% |

Nepal's per-capita emissions grew ~17x since 1990 but its global share is
still **0.048%** — statistically negligible. China alone accounts for nearly
32% of global CO2. Nepal bears some of the most severe physical consequences
(glacial instability, flash floods) of a warming trend it contributed almost
nothing to.

## Q5: 2026 event vs. all prior events combined

| | Deaths | Missing | Bridges destroyed |
|---|---|---|---|
| 2026 event alone | 903 | 4,247 | 32 |
| All prior events combined (1978–2025) | 286 | 28 | 31 |

The single 2026 event alone exceeds the combined death toll of every other
recorded event in this dataset, and the missing count (4,247) is 150x the
combined prior total.

## Limitations

- Sample size is small (10 events) — decade-level comparisons are directional,
  not statistically rigorous.
- Older events (1970s–2010s) likely undercounted due to sparser digital
  reporting; this understates historical frequency/severity vs. recent years.
- No formal EM-DAT bulk data was used (login-gated); figures for older events
  come from a single secondary academic source per event.
- Missing-person counts for 2026 are still climbing as of the latest source
  (Aug 29, 2026) — treat as a snapshot, not final.
