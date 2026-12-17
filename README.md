# h2study — Data and code for the paper on offshore-wind-coupled electrolysis projects in Europe (fsQCA)

**Paper (working title)**
Conditions for the Realization of Offshore-Wind-Coupled Electrolysis Projects in Europe and Implications for Korea's Hydrogen Policy: An fsQCA of 38 European Cases
(유럽 해상풍력 연계 수전해 사업의 성립 조건과 한국 수소정책에의 함의 — 유럽 사례 38건의 퍼지셋 질적비교분석)

**Author** Im Jeong-hyuk (임정혁), Department of Science and Technology Policy, Ajou University

This repository holds every data file, coding table, script and output used in the paper, so that the
analysis can be re-run and the coding checked. It is a self-contained extract of the author's wider
research repository (https://github.com/imioim/hydrogen); the full 96-page study and the data for the
companion papers (site/cost analysis, EU–Korea legal comparison) remain there.

## Contents

| Path | What it is | Used in |
|---|---|---|
| `paper/offshore_wind_electrolysis_fsQCA_ko_v4.1_2026-12.pdf` | Korean preprint, v4.1 (December 2026) | — |
| `paper/supplement_S1-S5_ko_v4.1_2026-12.pdf` (`.docx`) | Supplementary material S1–S5: Figure 1-1 tables, 89 European projects ≥50 MW, coding of the 38 cases, full fsQCA output, 16 Korean projects | Supplement |
| `data/00_source/IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx` | IEA Hydrogen Production Projects Database, June 2026 edition (CC BY 4.0, unchanged) | §1.1, §2.3, §3.1 |
| `data/00_source/summarize_electrolysis.py`, `electrolysis_summary_2026-06.csv` | Global electrolysis counts cited in §1.1 (projects, operational capacity, ≥100 MW, offshore-wind-dedicated) and the list of operational projects ≥100 MW; technology filter = all electrolysis labels, confidential-source aggregate rows excluded | §1.1 (footnote 2) |
| `data/01_european_cases/european_cases_coding_v6.xlsx` | Coding table of the 47 candidate cases (38 analysed + 9 excluded; the two Måde phases are excluded because the electrolyser draws on onshore test turbines) with the evidence for every membership score; sheet 코딩표 | §3.1–3.2, Supplement S3 |
| `data/01_european_cases/fsqca_input_v7.csv` | fsQCA input (38 main cases + 9 robustness cases; `exclude_candidate` = 1 marks the excluded). `OUT` follows IEA status checked against developer announcements (operational 1, FID/construction 0.9, DEMO or on hold 0.4, dormant 0.3, cancelled 0); `OUT_v6` = the same with DEMO 0.6; `OUT_v6` = earlier coding (demo = 0.6); `project_group`/`phase_keep` for the phase-collapsed robustness run | §3.2, §4 |
| `data/01_european_cases/fsqca_run_v7.R` | R script: necessity tests, truth table, conservative/parsimonious/intermediate solutions, negated outcome, all robustness runs (a)–(s), XY-plot data | §4, Supplement S4 |
| `data/01_european_cases/result_v7.txt` | Full R output (added after the run) | §4, Supplement S4 |
| `data/02_population_78/europe78_features_v2.xlsx` | 89 European electrolysis projects ≥ 50 MW (22 realized, 67 not realized; file name kept from the 78-project version, rows 79–89 added 2026-12-16): features per project with sources; sheet 표2-1 집계 = Table 2 | §2.3, Supplement S2 |
| `data/03_korea/korea_coding_tables_v4.xlsx` | 16 Korean renewable-electrolysis projects coded on the European scale (not used in fsQCA; comparison only) | §3.4, §5, Supplement S5 |
| `data/03_korea/offshore_permits_list_2026-10.csv` | Korean offshore-wind generation licences, tabulated from the Electricity Regulatory Commission register (2026-10-28) | §1.1 |
| `figures/fig1-1/` | Figure 1-1 (trend of European electrolysis projects by power source), script, data table (CSV ko/en and `fig1-1_data.xlsx` with pivot tables), PNG/PDF (ko/en) | §1.1, Supplement S1 |
| `figures/fig4-1/` | Figure 4-1 / Fig. 2 (XY plot of the core combination vs outcome, 38 cases), from `xyplot_core_v7_data.csv` produced by the R script | §4.2 |

## Reproducing the analysis

```bash
# fsQCA (R >= 4.2, package QCA >= 3.20)
cd data/01_european_cases
Rscript fsqca_run_v7.R          # writes result_v7.txt, xyplot_core_v7.{pdf,png}, xyplot_core_v7_data.csv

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

Calibration rules are in `european_cases_coding_v6.xlsx` (sheet 코딩기준) and Table 3-1 of the paper;
the Korean adaptation of the rules is in `korea_coding_tables_v4.xlsx` (sheet 코딩기준_v3).

## Versions

- `v6` coding tables: outcome calibrated as "facility built" (demo = 0.6); used in the 96-page study.
- `v7` input/script: outcome recalibrated as "commercial-scale realization" (demo = 0.4) for this paper;
  conditions and membership scores unchanged.
- 2026-12-16: baseline reduced to 38 cases (Måde I/II excluded as onshore-turbine supply); HOPE recoded to
  Belgium; the 50 MW population recounted to 89 projects; robustness runs (k)–(q) added. File names unchanged.
- 2026-12-17: status of Yara Sluiskil (Deltaurus 2) corrected to on hold (0.4; shelved by Yara, 25 Oct 2024) and
  North Sea Wind Power Hub restored to cancelled (0; partner-reported cancellation in the IEA database); runs (r)
  database status for the two developer-based recodings and (s) Lingen phase 1 excluded added. Core combination
  0.777/0.722/0.456.

## Licence

- Code (`*.R`, `*.py`): MIT License.
- Coding tables, feature tables and figure data produced by the author: CC BY 4.0.
- `data/00_source/IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx`: © IEA, redistributed under
  CC BY 4.0 as published by the IEA (https://www.iea.org/data-and-statistics/data-product/hydrogen-production-and-infrastructure-projects-database).

See `LICENSE` and `CITATION.cff`.
