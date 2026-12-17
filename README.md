# h2study — Data and code for the paper on offshore-wind-coupled electrolysis projects in Europe (fsQCA)

**Paper (working title)**
Conditions for the Realization of Offshore-Wind-Coupled Electrolysis Projects in Europe and Implications for Korea's Hydrogen Policy: An fsQCA of 45 European Cases
(유럽 해상풍력 연계 수전해 사업의 성립 조건과 한국 수소정책에의 함의 — 유럽 사례 45건의 퍼지셋 질적비교분석)

Version 2.0.0 (2026-12-17): population widened to 45 cases and the condition INTEGRATION introduced; see `CHANGELOG.md` for every data correction since the first release.

**Author** Im Jeong-hyuk (임정혁), Department of Science and Technology Policy, Ajou University

This repository holds every data file, coding table, script and output used in the paper, so that the
analysis can be re-run and the coding checked. It is a self-contained extract of the author's wider
research repository (https://github.com/imioim/hydrogen); the full 96-page study and the data for the
companion papers (site/cost analysis, EU–Korea legal comparison) remain there.

## Contents

| Path | What it is | Used in |
|---|---|---|
| `paper/offshore_wind_electrolysis_fsQCA_ko_v5.0_2026-12.pdf` | Korean preprint, v5.0 (December 2026; 45 cases, release 2.0.0) | — |
| `paper/supplement_S1-S6_ko_v5.0_2026-12.pdf` (`.docx`) | Supplementary material S1–S6 of the Korean edition v5.0 (45 cases, release 2.0.0): Figure 1-1 tables, 89 European projects ≥ 50 MW, coding of the 45 cases with the nine excluded records and the screening of 69 concept/feasibility records, full fsQCA output, Korean projects, necessity and path memberships | CC BY 4.0 |
| `data/00_source/IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx` | IEA Hydrogen Production Projects Database, June 2026 edition (CC BY 4.0, unchanged) | §1.1, §2.3, §3.1 |
| `data/00_source/summarize_electrolysis.py`, `electrolysis_summary_2026-06.csv` | Global electrolysis counts cited in §1.1 (projects, operational capacity, ≥100 MW, offshore-wind-dedicated) and the list of operational projects ≥100 MW; technology filter = all electrolysis labels, confidential-source aggregate rows excluded | §1.1 (footnote 2) |
| `data/01_european_cases/european_cases_coding_v7.xlsx` | Coding table of the 57 candidate records (45 analysed, 9 excluded from the population, 2 government demonstration concepts kept for robustness only, 1 awaiting source confirmation) with the evidence, the correction history (column 코딩 비고, dated) and per-condition evidence status (A/B/C) for every membership score; sheets 코딩표, 코딩 지침, fsQCA 설계, fsQCA 소속값 | §3.1–3.2, Supplement S3 |
| `data/01_european_cases/screening_concept_feasibility_2026-12.csv` | Screening of the 69 IEA concept/feasibility-stage European offshore-wind electrolysis records against primary sources (status change, evidence, decision, search date); 7 records were admitted to the population | §3.1 |
| `data/01_european_cases/screening_non_offshore_label_2026-12.csv` | Keyword screening of European electrolysis records not labelled offshore wind in the IEA database (19 hits, decisions; H2ermes admitted on the strength of the Clean Hydrogen Observatory record) | §3.1 |
| `data/01_european_cases/fsqca_input_v8.csv` | fsQCA input (45 main cases; `exclude_candidate` 1 = excluded from the population, 2 = robustness only, 3 = test electrolyser ancillary to a wind farm, excluded). Conditions PORT, GRID, OFFTAKE, INTEGRATION (physical integration of production and consumption: same site or operating pipeline 1, pipeline at FID/under construction 0.67, planned pipeline or truck delivery 0.33, no link or shipping 0), SMALL, SUPPORT; `LOCAL` (previous scale) and `SUPPORT_opex` (capex 0.67 / capex + operating support 1) kept for the staged analyses; `ev_*` = evidence status per condition (A primary source, B literature, C unconfirmed). `OUT` follows project status checked against primary sources as of 2026-06-30 (operational 1, FID/construction 0.9, DEMO or on hold 0.4, dormant 0.3, cancelled 0); `OUT_v6` = the same with DEMO 0.6 | §3.2, §4 |
| `data/01_european_cases/fsqca_run_v8.R` | R script: necessity tests, truth tables and the three solutions for realization and non-realization (main model A3), the staged analyses A1/A2/A4/A5 (38 vs 45 cases, LOCAL vs INTEGRATION, SUPPORT vs SUPPORT_opex), robustness runs (a)–(z), XY-plot data | §4, Supplement S4 |
| `data/01_european_cases/result_v8.txt` | Full R output | §4, Supplement S4 |
| `data/02_population_78/europe78_features_v2.xlsx` | 89 European electrolysis projects ≥ 50 MW whose IEA status is beyond concept/feasibility (22 realized, 67 not realized; file name kept from the 78-project version, rows 79–89 added 2026-12-16; the 7 cases admitted on 2026-12-17 are concept/feasibility records in the IEA database and therefore do not enter this count): features per project with sources; sheet 표2-1 집계 = Table 2 | §2.3, Supplement S2 |
| `data/03_korea/korea_coding_tables_v5.xlsx` | 16 Korean renewable-electrolysis projects coded on the European scale (not used in fsQCA; comparison only) | §3.4, §5, Supplement S5 |
| `data/03_korea/offshore_permits_list_2026-10.csv` | Korean offshore-wind generation licences, tabulated from the Electricity Regulatory Commission register (2026-10-28) | §1.1 |
| `figures/fig1-1/` | Figure 1-1 (trend of European electrolysis projects by power source), script, data table (CSV ko/en and `fig1-1_data.xlsx` with pivot tables), PNG/PDF (ko/en) | §1.1, Supplement S1 |
| `figures/fig4-1/` | Figure 4-1 / Fig. 2 (XY plot of the non-realization solution vs non-realization, 45 cases), from `xyplot_nout_v8_data.csv` produced by the R script | §4.2 |

## Reproducing the analysis

```bash
# fsQCA (R >= 4.2, package QCA >= 3.20)
cd data/01_european_cases
Rscript fsqca_run_v8.R > /dev/null   # writes result_v8.txt, xyplot_nout_v8.{pdf,png}, xyplot_nout_v8_data.csv

# Section 1.1 global counts (Python >= 3.9, openpyxl)
cd data/00_source
python summarize_electrolysis.py   # writes electrolysis_summary_2026-06.csv

# Figure 1-1 (Python >= 3.9, openpyxl, matplotlib)
cd figures/fig1-1
python make_fig1_1.py           # Korean labels
python make_fig1_1.py --lang en # English labels

# Figure 4-1 (after the R script; Python >= 3.9, pandas, matplotlib)
cd figures/fig4-1
python make_fig4_1.py           # Korean and English, PNG and PDF
```

Calibration rules are in `european_cases_coding_v7.xlsx` (sheets 코딩 지침 and fsQCA 설계) and Table 3-1 of the paper;
the Korean adaptation of the rules is in `korea_coding_tables_v5.xlsx` (sheet 코딩기준_v3).

## Versions

Release history (details in `CHANGELOG.md`):

- **2.0.0 (2026-12-17)** — population widened from 38 to 45 cases after a primary-source screening of the 69
  concept/feasibility-stage records and of records not labelled offshore wind; Yara Sluiskil (Haddock) corrected
  to cancelled with IPCEI support; condition LOCAL replaced by INTEGRATION (physical integration of production and
  consumption, pipeline-area definition of the production site); SUPPORT_opex and per-condition evidence status
  added; staged analyses A1–A5 and robustness runs (t)–(z) added. Files renamed to `_v8` (input, script, result)
  and `_v7` (coding table). Main result: no sufficient configuration for realization; non-realization =
  GRID·~OFFTAKE + ~PORT·~OFFTAKE·~INTEGRATION·~SUPPORT (consistency 0.971, PRI 0.965, coverage 0.456).
- **1.2.0 (2026-12-17)** — Yara Sluiskil on hold (0.4), North Sea Wind Power Hub cancelled; runs (r), (s).
- **1.1.0 (2026-12-16)** — baseline 38 cases (Måde I/II excluded); 50 MW population recounted to 89; runs (k)–(q).
- **1.0.0 (2026-12-13)** — first release: 40 cases, outcome recalibrated to commercial-scale realization (demo 0.4).

Case-level decisions and their dates are recorded in the coding table (column 코딩 비고 and 검토) and in the two
screening files; the `v6` coding tables of the 96-page study (demo = 0.6) are kept in the git history.

## Licence

- Code (`*.R`, `*.py`): MIT License.
- Coding tables, feature tables and figure data produced by the author: CC BY 4.0.
- `data/00_source/IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx`: © IEA, redistributed under
  CC BY 4.0 as published by the IEA (https://www.iea.org/data-and-statistics/data-product/hydrogen-production-and-infrastructure-projects-database).

See `LICENSE` and `CITATION.cff`.
