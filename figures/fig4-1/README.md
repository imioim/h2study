# Figure 4-1 — XY plot of the core combination against the outcome

* `make_fig4_1.py` reads `../../data/01_european_cases/xyplot_core_v7_data.csv`
  (written by `fsqca_run_v7.R` after the main run) and writes
  `fig4-1_xyplot.png/.pdf` (Korean) and `fig4-1_xyplot_en.png/.pdf` (English).
* x = min(OFFTAKE, SMALL, SUPPORT), y = OUT; the diagonal is the sufficiency line.
  Consistency 0.792 and coverage 0.456 are computed from the same 40 rows.
* Cases sharing a coordinate are drawn as one marker scaled by the count, the count printed beside it.
  The DEMO and dormant cases that share (0, 0.4) are offset sideways by 0.03.
* Status groups: Operational and FID/Construction = commercial-scale realised (13); DEMO (3);
  Dormant and On hold (12); Cancelled (12).

```
python make_fig4_1.py            # both languages
python make_fig4_1.py --lang en
```
