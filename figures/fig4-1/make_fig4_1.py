#!/usr/bin/env python3
"""Figure 4-1: XY plot of the non-realization solution against non-realization (v8).

Input : ../../data/01_european_cases/xyplot_nout_v8_data.csv (written by fsqca_run_v8.R)
Output: fig4-1_xyplot.png / .pdf (Korean) and fig4-1_xyplot_en.png / .pdf (English)

usage: python make_fig4_1.py [--lang ko|en|both]

Method
1. x = membership in the solution GRID*~OFFTAKE + ~PORT*~OFFTAKE*~INTEGRATION*~SUPPORT (fuzzy max of the two
   path minima), y = membership in non-realization (NOUT = 1 - OUT); the diagonal is the sufficiency line.
2. Cases are grouped by status: Operational / FID-Construction (operational or committed), DEMO,
   Dormant / On hold, Cancelled.
3. Cases sharing one coordinate are drawn as one marker whose size grows with the count (count printed
   beside it); groups sharing one coordinate are offset sideways by 0.03.
4. Consistency = sum(min(x, y)) / sum(x); coverage = sum(min(x, y)) / sum(y), over the same 45 rows.
"""
import argparse, os, sys
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager as fm
from matplotlib.lines import Line2D

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "..", "data", "01_european_cases", "xyplot_nout_v8_data.csv")

GRP = {"Operational": "commercial", "FID/Construction": "commercial", "DEMO": "demo",
       "Cancelled": "cancelled", "Dormant": "dormant", "On hold": "dormant"}
STY = {"commercial": dict(marker="o", color="#257de0", mfc="#257de0", z=4),
       "demo":       dict(marker="o", color="#555555", mfc="white",   z=3),
       "dormant":    dict(marker="D", color="#8a8a8a", mfc="#c9c9c9", z=2),
       "cancelled":  dict(marker="^", color="#f47230", mfc="#f47230", z=3)}
ORDER = ["commercial", "demo", "dormant", "cancelled"]
TXT = {"ko": dict(xl="중단 해 소속값\n(GRID·~OFFTAKE + ~PORT·~OFFTAKE·~INTEGRATION·~SUPPORT)", yl="중단(~OUT) 소속값",
                  st="일관성 {:.3f}, 피복도 {:.3f}",
                  lab={"commercial": "가동·투자 결정 ({})", "demo": "실증 ({})",
                       "dormant": "휴면·보류 ({})", "cancelled": "철회 ({})"}),
       "en": dict(xl="Membership in the solution for non-realization\n(GRID·~OFFTAKE + ~PORT·~OFFTAKE·~INTEGRATION·~SUPPORT)", yl="Membership in non-realization (~OUT)",
                  st="consistency {:.3f}\ncoverage {:.3f}",
                  lab={"commercial": "Operational or committed ({})", "demo": "Demonstration ({})",
                       "dormant": "Dormant/on hold ({})", "cancelled": "Cancelled ({})"})}


def set_style():
    for cand in ["/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", "C:/Windows/Fonts/malgun.ttf",
                 "/System/Library/Fonts/AppleSDGothicNeo.ttc"]:
        if os.path.exists(cand):
            fm.fontManager.addfont(cand)
            plt.rcParams["font.family"] = fm.FontProperties(fname=cand).get_name()
            break
    plt.rcParams.update({"font.size": 9, "axes.labelsize": 9, "axes.titlesize": 9, "legend.fontsize": 8,
                         "xtick.labelsize": 7, "ytick.labelsize": 7, "axes.unicode_minus": False,
                         "axes.spines.top": False, "axes.spines.right": False, "axes.linewidth": 0.8,
                         "xtick.direction": "out", "ytick.direction": "out", "xtick.major.width": 0.8,
                         "ytick.major.width": 0.8, "legend.frameon": False, "savefig.dpi": 400,
                         "savefig.bbox": "tight", "savefig.pad_inches": 0.02, "pdf.fonttype": 42, "ps.fonttype": 42})


def load():
    d = pd.read_csv(SRC)
    d["grp"] = d["status"].map(GRP)
    if d["grp"].isna().any():
        sys.exit("unknown status: " + ", ".join(sorted(d.loc[d.grp.isna(), "status"].unique())))
    d["X"] = d["SOL_NOUT"]; d["Y"] = d["NOUT"]
    mn = d[["X", "Y"]].min(axis=1).sum()
    incl, cov = mn / d["X"].sum(), mn / d["Y"].sum()
    t = d.groupby(["X", "Y", "grp"]).size().reset_index(name="n")
    t["x"] = t["X"]
    # groups sharing one coordinate are offset sideways
    for (x0, y0), g in t.groupby(["X", "Y"]):
        if len(g) > 1:
            k = len(g); offs = np.linspace(-0.03 * (k - 1) / 2, 0.03 * (k - 1) / 2, k)
            for o, idx in zip(offs, g.sort_values("grp").index): t.loc[idx, "x"] = x0 + o
    counts = d["grp"].value_counts().to_dict()
    return d, t, incl, cov, counts


def draw(lang, t, incl, cov, counts, stem):
    L = TXT[lang]
    fig, ax = plt.subplots(figsize=(3.5, 3.55))
    ax.plot([0, 1], [0, 1], color="#9a9a9a", lw=0.8, zorder=1)
    ax.axhline(0.5, color="#d0d0d0", lw=0.6, ls=(0, (3, 3)), zorder=0)
    ax.axvline(0.5, color="#d0d0d0", lw=0.6, ls=(0, (3, 3)), zorder=0)
    for _, r in t.iterrows():
        s = STY[r.grp]
        ms = 5 + 2.2 * np.sqrt(r.n - 1)
        ax.plot(r.x, r.Y, marker=s["marker"], ms=ms, mfc=s["mfc"], mec=s["color"], mew=0.9, ls="none", zorder=s["z"])
        if r.n >= 2:
            if r.grp == "demo":
                off, ha, va = (0, ms * 0.55 + 2), "center", "bottom"
            else:
                off, ha, va = (ms * 0.55 + 3, 0), "left", "center"
            ax.annotate(str(r.n), (r.x, r.Y), xytext=off, textcoords="offset points",
                        ha=ha, va=va, fontsize=7, color="#6B6B6B")
    ax.text(0.98, 0.01, L["st"].format(incl, cov), transform=ax.transAxes, ha="right", va="bottom",
            fontsize=8, color="#6B6B6B")
    ax.set_xlim(-0.06, 1.06); ax.set_ylim(-0.06, 1.06)
    ax.set_xticks(np.arange(0, 1.01, 0.2)); ax.set_yticks(np.arange(0, 1.01, 0.2))
    ax.set_xlabel(L["xl"]); ax.set_ylabel(L["yl"])
    h = [Line2D([], [], marker=STY[g]["marker"], ms=5, mfc=STY[g]["mfc"], mec=STY[g]["color"], mew=0.9,
                ls="none", label=L["lab"][g].format(counts.get(g, 0))) for g in ORDER]
    ax.legend(handles=h, loc="lower right", bbox_to_anchor=(1.0, 0.13), handletextpad=0.4,
              borderaxespad=0, labelspacing=0.35)
    ax.set_aspect("equal")
    fig.savefig(os.path.join(HERE, stem + ".png"))
    fig.savefig(os.path.join(HERE, stem + ".pdf"))
    plt.close(fig)
    return stem


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lang", default="both", choices=["ko", "en", "both"])
    a = ap.parse_args()
    set_style()
    d, t, incl, cov, counts = load()
    print(f"cases {len(d)}  consistency {incl:.3f}  coverage {cov:.3f}  groups {counts}")
    for lang in (["ko", "en"] if a.lang == "both" else [a.lang]):
        print("wrote", draw(lang, t, incl, cov, counts, "fig4-1_xyplot" + ("_en" if lang == "en" else "")))


if __name__ == "__main__":
    main()
