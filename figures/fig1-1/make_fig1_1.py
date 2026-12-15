"""Figure 1-1: European electrolysis projects by dedicated power source and year.

Source: IEA Hydrogen Production Projects Database, June 2026 edition
        (data/00_source/IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx, CC BY 4.0).
Scope : Europe = EU-27 + GBR, NOR, ISL, CHE; Technology in {ALK, PEM, AEM, SOEC, Other Electrolysis
        (both spellings in the source), Electrolysis}; the aggregated rows "Other projects from
        confidential sources" are excluded.
Panels: (a) Operational + DEMO by year online, 2015-2025 (MWel)
        (b) FID/Construction by expected online year, 2026-2029 (MWel)
        (c) Feasibility study + Concept by expected online year, 2027-2035 (GWel)
Power-source classes follow the "If dedicated renewables, type of renewable" column:
  Offshore wind / Onshore wind / Solar PV / Hydropower kept as is;
  "Others/Various" and dedicated-renewable rows with unknown type -> 복합·기타 재생;
  Grid, Grid+Renewables, Nuclear, Other/Unknown -> 계통·미상.
Rows without a year online are excluded.

Usage: python make_fig1_1.py [--lang ko|en]
Outputs: fig1-1_trend.png (300 dpi), fig1-1_trend.pdf, fig1-1_data.csv
"""
import argparse, collections, csv, os, sys
import openpyxl
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import font_manager as fm

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', '..', 'data', '00_source',
                   'IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx')
EU = {'AUT','BEL','BGR','HRV','CYP','CZE','DNK','EST','FIN','FRA','DEU','GRC','HUN','IRL','ITA',
      'LVA','LTU','LUX','MLT','NLD','POL','PRT','ROU','SVK','SVN','ESP','SWE','GBR','NOR','ISL','CHE'}
TECH = {'ALK', 'PEM', 'AEM', 'SOEC', 'Other Electrolysis', 'Other electrolysis', 'Electrolysis'}

LABELS = {
    'ko': dict(cats=['해상풍력', '육상풍력', '태양광', '수력', '복합·기타 재생', '계통·미상'],
               titles=['(a) 가동 중(실증 포함): 가동 연도별 신규 용량',
                       '(b) 투자 결정·건설 중: 예정 가동 연도',
                       '(c) 계획(타당성 조사·구상): 예정 가동 연도'],
               ylab='수전해 용량({}el)', n='{}건'),
    'en': dict(cats=['Offshore wind', 'Onshore wind', 'Solar PV', 'Hydropower', 'Mixed/other renewable', 'Grid/unknown'],
               titles=['(a) Operational (incl. demo): new capacity by year online',
                       '(b) FID/under construction: expected year online',
                       '(c) Planned (feasibility/concept): expected year online'],
               ylab='Electrolyser capacity ({}el)', n='n={}'),
}
COLORS = ['#257de0', '#f47230', '#00b894', '#f2a600', '#ee7fac', '#008a17']
HATCHES = ['', '//', '', '..', 'xx', '']


def load_rows():
    wb = openpyxl.load_workbook(SRC, read_only=True)
    ws = wb['Hydrogen production projects']
    rows = []
    for i, r in enumerate(ws.iter_rows(values_only=True)):
        if i < 2 or r[2] not in EU or str(r[6]) not in TECH:
            continue
        if 'confidential' in str(r[1]).lower():
            continue
        rows.append(dict(year=r[3], status=r[5], ptype=str(r[8]), ded=r[9], mw=r[26] or 0))
    return rows


def cat_index(x):
    d = x['ded']; p = x['ptype']
    if d == 'Offshore wind': return 0
    if d == 'Onshore wind': return 1
    if d == 'Solar PV': return 2
    if d == 'Hydropower': return 3
    if d == 'Others/Various' or (p == 'Dedicated renewable' and d in ('Unknown', None, 'N/A')): return 4
    return 5


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--lang', default='ko', choices=['ko', 'en'])
    lang = ap.parse_args().lang; L = LABELS[lang]
    if lang == 'ko':
        for cand in ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc', 'C:/Windows/Fonts/malgun.ttf']:
            if os.path.exists(cand):
                plt.rcParams['font.family'] = fm.FontProperties(fname=cand).get_name(); break
    plt.rcParams['axes.unicode_minus'] = False
    rows = load_rows()
    panels = [({'Operational', 'DEMO'}, list(range(2015, 2026)), 'MW'),
              ({'FID/Construction'}, list(range(2026, 2030)), 'MW'),
              ({'Feasibility study', 'Concept'}, list(range(2027, 2036)), 'GW')]
    fig, axes = plt.subplots(1, 3, figsize=(13, 4.4), gridspec_kw={'width_ratios': [1.25, 0.8, 1.2]})
    table = []
    for k, (ax, (st, yrs, unit)) in enumerate(zip(axes, panels)):
        cap = collections.defaultdict(float); cnt = collections.defaultdict(int)
        for x in rows:
            if x['status'] in st and x['year'] in yrs:
                c = cat_index(x); cap[(x['year'], c)] += x['mw']; cnt[(x['year'], c)] += 1
        div = 1000.0 if unit == 'GW' else 1.0
        bottom = [0.0] * len(yrs)
        for c in range(6):
            vals = [cap[(y, c)] / div for y in yrs]
            ax.bar(yrs, vals, bottom=bottom, color=COLORS[c], hatch=HATCHES[c], edgecolor='white',
                   linewidth=0.8, width=0.72, label=L['cats'][c])
            bottom = [b + v for b, v in zip(bottom, vals)]
            for y in yrs: table.append((L['titles'][k][:3], y, L['cats'][c], round(cap[(y, c)], 1), cnt[(y, c)]))
        for y, b in zip(yrs, bottom):
            n = sum(cnt[(y, c)] for c in range(6))
            if n: ax.text(y, b, L['n'].format(n), ha='center', va='bottom', fontsize=7.5, color='#444444')
        ax.set_title(L['titles'][k], fontsize=10, loc='left'); ax.set_ylabel(L['ylab'].format(unit), fontsize=9)
        ax.set_xticks(yrs); ax.set_xticklabels([str(y) for y in yrs], fontsize=8); ax.tick_params(axis='y', labelsize=8)
        ax.spines[['top', 'right']].set_visible(False); ax.grid(axis='y', color='#e5e5e5', linewidth=0.6)
        ax.set_axisbelow(True); ax.margins(y=0.12)
    h, lab = axes[0].get_legend_handles_labels()
    fig.legend(h, lab, loc='lower center', ncol=6, frameon=False, fontsize=9, bbox_to_anchor=(0.5, -0.02))
    fig.tight_layout(rect=(0, 0.06, 1, 1))
    suffix = '' if lang == 'ko' else '_en'
    fig.savefig(os.path.join(HERE, f'fig1-1_trend{suffix}.png'), dpi=300, bbox_inches='tight')
    fig.savefig(os.path.join(HERE, f'fig1-1_trend{suffix}.pdf'), bbox_inches='tight')
    with open(os.path.join(HERE, f'fig1-1_data{suffix}.csv'), 'w', newline='', encoding='utf-8-sig') as f:
        w = csv.writer(f); w.writerow(['panel', 'year', 'power_source', 'MWel', 'n']); w.writerows(table)
    print('done', len(rows), 'European electrolysis projects')


if __name__ == '__main__':
    main()
