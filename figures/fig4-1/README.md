# Figure 4-1 — XY plot of the non-realization solution against non-realization (v8)

* `make_fig4_1.py` reads `../../data/01_european_cases/xyplot_nout_v8_data.csv`
  (written by `fsqca_run_v8.R` after the main run) and writes
  `fig4-1_xyplot.png/.pdf` (Korean) and `fig4-1_xyplot_en.png/.pdf` (English).
* x = membership in the intermediate solution for non-realization,
  GRID·~OFFTAKE + ~PORT·~OFFTAKE·~INTEGRATION·~SUPPORT (fuzzy max of the two path minima);
  y = membership in non-realization (~OUT = 1 − OUT); the diagonal is the sufficiency line.
  Consistency and coverage printed on the figure are computed from the same 45 rows.
* Cases sharing a coordinate are drawn as one marker scaled by the count, the count printed beside it;
  groups sharing one coordinate are offset sideways by 0.03.
* Status groups: Operational and FID/Construction (operational or committed); DEMO; Dormant and On hold; Cancelled.
* Until 2026-12-17 the figure showed the core combination OFFTAKE·SMALL·SUPPORT against OUT (38 cases); see CHANGELOG.md.

```
python make_fig4_1.py            # both languages
python make_fig4_1.py --lang en
```
