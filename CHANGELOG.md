# Changelog — data collection and coding corrections

Every change to the population, the outcome, the condition scales and individual case scores, in date order.
Case-level evidence (URLs, search dates) is in `data/01_european_cases/european_cases_coding_v7.xlsx`,
sheet 코딩표, columns 코딩 비고 and 검토; the two screening files record the decisions on records that were
not in the original population. Changes before the first public release (2026-12-13) are reconstructed from the
dated notes in the coding table; the earlier v4/v5 coding of the 96-page study is not reproduced here.

## 2.0.0 — 2026-12-17

**Nordsee Two electrolyser (IEA 1805): verified and excluded from the analysis.** The presentation of the
N2OWF project at the CINEA Innovation Fund workshop on permitting (7 May 2025, slide 152) states that work on the
hydrogen electrolyser was stopped because the area is not designated for hydrogen production and the permitting and
certification standards were unclear. The 4 MW unit was ancillary equipment on the substation of a 433 MW wind farm
(hydrogen for vessel fuel and emergency power), a test unit and not an electrolysis project, so it is excluded from
the analysis; `exclude_candidate` = 3 now means "test unit ancillary to a wind farm, excluded", and robustness run (u),
which had added it, is removed from `fsqca_run_v8.R` and `result_v8.txt`. No other data value or result changes.

**Follow-up on the same day (no change to data values or results).**
- `screening_concept_feasibility_2026-12.csv`: the verdict rows for Herne Bay (IEA 1393) and Flotta Hydrogen Hub
  (IEA 1342) now record their admission and the primary sources (Kent County Council; Orkney Islands Council), and
  the row for the Nordsee Two electrolyser (IEA 1805) records that it awaits confirmation and enters the robustness
  runs only. The rows had been written before these cases were verified.
- `paper/`: supplement rebuilt for the 45-case edition (S1–S6); the Korean manuscript PDF is replaced by the
  45-case edition v5.0; the v4.1 files are removed.
- `docs/index.html` and `docs/fig4-1_xyplot.png` aligned with the 45-case results.

**Population (38 → 45 main cases).**
- All 69 IEA concept/feasibility-stage European offshore-wind electrolysis records were checked against
  developer, government and permitting sources for a termination, suspension or permit refusal dated on or
  before 2026-06-30 (`screening_concept_feasibility_2026-12.csv`). Admitted: HyNetherlands 1st phase (NL, 100 MW;
  Dutch IPCEI evaluation report of April 2026 lists it as stopped), Herne Bay (UK, 17.5 MW; Kent County Council
  Growing Places Fund report: unable to proceed because of the green-power supply), Flotta Hydrogen Hub (UK; Orkney
  Islands Council strategy, June 2025: paused in 2024 over offtake uncertainty), Salamander (UK; hydrogen option
  withdrawn in the April 2024 offshore EIA), OX2 Neptunus Hub (SE; permit refused by the Swedish government on
  2024-11-04), Power2X Pärnu (EE; developer informed the city in July 2025 that the project was halted).
- European electrolysis records not labelled offshore wind were screened by keyword
  (`screening_non_offshore_label_2026-12.csv`; 19 hits, none admitted). H2ermes (NL, 100 MW; IEA power type
  "Other/Unknown") was admitted because the Clean Hydrogen Observatory record states a connection to nearby offshore
  wind and the Dutch IPCEI evaluation report lists it as stopped. Primary sources take precedence over the IEA
  status and power-type labels; the IEA database remains the sampling frame (projects absent from it, e.g.
  Vattenfall HT1 Aberdeen, are not added).
- No concept/feasibility record reached FID or construction before 2026-06-30 (checked for Uniper H2Maasvlakte,
  VoltH2, Humber H2ub, H2APEX and Deutsche ReGas Lubmin, H2 Energy Esbjerg, Nordsee Two).
- The two Dutch government offshore-electrolysis demonstration concepts (RVO demo 1 and 2, preparation stopped in
  September 2025) are kept for robustness only (`exclude_candidate` = 2): no developer, site or offtaker to code.
  The Nordsee Two 4 MW offshore electrolyser (`exclude_candidate` = 3) awaits confirmation of the CINEA workshop
  document cited by a reviewer.
- Unit of analysis stated: one electrolyser investment unit (phase) with its own permit/FID; later phases of a
  stopped first phase, programme-level records and hydrogen options not named in a permit, EIA or funding
  application are excluded; duplicate IEA records (Offshore-to-X 1111/1112, Lhyfe–wpd/SoutH2Port) count once.

**Case corrections.**
- Yara Sluiskil (Deltaurus 2) – Haddock: cancelled (0), SUPPORT 1. The Dutch IPCEI hydrogen evaluation report
  (status 2026-04-30) lists Haddock as stopped with a final grant of 0 after an award of EUR 110.8 m in December 2022
  (RVO project 54080). Supersedes the 1.2.0 coding (on hold 0.4, SUPPORT 0.45).
- Gigastack phases I and II stay cancelled: ORSTED GIGASTACK LIMITED was dissolved on 2025-11-04 (Companies House).
- All 13 cancelled cases re-checked individually (none moved to on hold or in progress).

**Conditions.**
- LOCAL (same site 1 / pipeline 0.55 / export 0) replaced in the main model by INTEGRATION, the physical
  integration of production and consumption under a pipeline-area definition of the production site: same site or
  operating hydrogen pipeline 1; pipeline at FID or under construction 0.67; planned pipeline (before FID) or truck
  delivery 0.33; no link or shipping 0; status as of 2026-06-30 with case-specific evidence of the pipeline section
  (Rotterdam 32 km pipeline inaugurated 2026-05-20 → Holland Hydrogen 1 and ELYgator 1; GET H2: Lingen–Bad Bentheim
  section operating since March 2025, Lingen–Marl flow only in August 2026 → 0.67). LOCAL is kept for the staged
  comparison.
- SUPPORT scale unchanged in the main model; SUPPORT_opex added (none 0 / applied-not-obtained 0.33 /
  capital-stage award 0.67 / capital plus operating-stage support 1; only ELYgator, OWE round 2 of July 2025,
  scores 1).
- Evidence status per condition (`ev_OFFTAKE`, `ev_SUPPORT`, `ev_INTEGRATION`: A primary source, B literature or
  press, C unconfirmed) added; unconfirmed values are coded as absent in the main model and tested in runs (v) and (w).
- OFFTAKE for the new cases: HyNetherlands 1 and H2ermes 1 (consortium offtaker OCI/BioMCN, Tata Steel), Herne Bay 1
  (bus supply contracts, 2019 application), Salamander 0.33 (SGN memorandum), others 0.

**Analysis.**
- Main model A3 (45 cases, INTEGRATION, SUPPORT). Staged analyses A1 (38, LOCAL, SUPPORT), A2 (45, LOCAL, SUPPORT),
  A4 (45, LOCAL, SUPPORT_opex), A5 (45, INTEGRATION, SUPPORT_opex) reported alongside.
- Robustness runs added: (t) RVO demos included, (u) Nordsee Two included, (v) unconfirmed conditions at 0.45/0.55,
  (w) cases with two or more unconfirmed conditions excluded, (x) Flotta 0.3 and Pärnu 0, (y) INTEGRATION scale
  variants (truck 0.67; planned pipeline 0.67), (z) Pärnu and Salamander excluded; (l) extended with SMALL 0.33 and
  exclusion; (r) now concerns Offshore-to-X only; (g) now includes all 57 records.
- Figure 4-1 now plots membership in the non-realization solution against non-realization.
- Files renamed: `fsqca_input_v8.csv`, `fsqca_run_v8.R`, `result_v8.txt`, `european_cases_coding_v7.xlsx`.

## 1.2.0 — 2026-12-17 (morning)

- Yara Sluiskil recoded from dormant (0.3) to on hold (0.4) on the basis of Yara's Q3 2024 statement (shelved);
  North Sea Wind Power Hub restored from dormant to cancelled (partner-reported cancellation in the IEA database).
- Robustness runs (r) IEA status for the two developer-based recodings and (s) Lingen phase 1 excluded.
- Fig. 4-1 legend relabelled "Operational or committed".

## 1.1.0 — 2026-12-16

- Baseline reduced from 40 to 38 cases: Måde I/II (European Energy) excluded because the electrolyser draws on
  onshore test turbines (IEA label offshore wind).
- HOPE recorded under Belgium (demonstration off Ostend; IEA lists Germany).
- 50 MW population recounted from 78 to 89 projects (IEA references 5, 970, 1192, 1374, 1394, 1608, 1676, 1910,
  1987, 2177, 2516 added); columns for grey-hydrogen replacement and industrial/port siting added so that Table 2
  can be reproduced from the file.
- Korean comparison cases: six OUT values restored to the status rule; K2-14 SUPPORT 0.
- Robustness runs (k) ONSHORE as seventh condition, (l) unknown-capacity cases SMALL 0.67, (m) Måde included,
  (n)–(p) H2Mare and Lingen pilot scored as demonstrations, (q) project-level merge with summed capacity.

## 1.0.0 — 2026-12-13

- First public release (40 cases, v7 input): outcome recalibrated from "facility built" (demo 0.6, v6 of the 96-page
  study) to commercial-scale realization (demo 0.4); conditions PORT, GRID, OFFTAKE, LOCAL, SMALL, SUPPORT.

## Pre-release coding history (from the dated notes in the coding table)

- 2026-12-02 (coding table v6): OFFTAKE rule extended — a binding supply contract or a consortium member that is the
  final consumer scores 1 (applied to Hyoffwind, RWE–ArcelorMittal, Gigastack I/II, NortH2 1).
- 2026-11-16: Lingen pilot 14 MW — Lower Saxony grant EUR 8 m, not IPCEI (SUPPORT 0.55), hydrogen used on site
  (LOCAL 1); Holland Hydrogen 1 — IPCEI national grant EUR 150 m confirmed (SUPPORT 1); Hyoffwind — no binding
  contract at FID (OFFTAKE 0.33, later 1 under the v6 rule); Power-to-Methanol Antwerp and Yara — announced size
  100 MW (SMALL 0.67); AMpHytrite — no termination found, kept as demonstration.
- 2026-11-08: AquaSector — reason changed to regulatory delay (SEN-1 tender not held); Dogger Bank — hydrogen option
  dropped after the 400 kV grid connection point was fixed (February 2024).
- 2026-10-26: full re-verification of the 40 cases by web search; rule introduced to separate dormant (proposal
  still listed, no announcement: 0.3) from cancelled (announced cancellation or absence from the official status
  report: 0); Offshore-to-X, Hyport 2, Aghada 2/3, Green Marlin, NortH2 1, DJEWELS 2, Shell–Mitsubishi 1, NeptHyne 2,
  H2opZee decided under this rule; DJEWELS 1 FID (2026-05-21) recorded.
