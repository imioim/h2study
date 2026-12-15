"""Global electrolysis project counts cited in Section 1.1 (footnote 1).

Source: IEA Hydrogen Production Projects Database, June 2026 edition
        (IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx, CC BY 4.0).
Scope : Technology in {ALK, PEM, AEM, SOEC, Other Electrolysis (both spellings), Electrolysis};
        the aggregated rows "Other projects from confidential sources" are excluded.
Output: electrolysis_summary_2026-06.csv (one row per statistic, with the filter used).

Usage: python summarize_electrolysis.py
"""
import csv, os
import openpyxl

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'IEA_Hydrogen_Production_Projects_Database_2026-06.xlsx')
TECH = {'ALK', 'PEM', 'AEM', 'SOEC', 'Other Electrolysis', 'Other electrolysis', 'Electrolysis'}


def num(v):
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def main():
    wb = openpyxl.load_workbook(SRC, read_only=True)
    ws = wb['Hydrogen production projects']
    rows = []
    for i, r in enumerate(ws.iter_rows(values_only=True)):
        if i < 2 or str(r[6]) not in TECH or 'confidential' in str(r[1]).lower():
            continue
        rows.append(dict(ref=r[0], name=r[1], country=r[2], status=r[5], tech=r[6], ptype=str(r[8]), ded=r[9],
                         mw=num(r[26]), use=[c for c, v in zip(
                             ['Refining', 'Ammonia', 'Methanol', 'Iron & steel', 'Other industries', 'Mobility',
                              'Power', 'Grid inj.', 'CHP', 'Domestic heat', 'Biofuels', 'Synfuels',
                              'CH4 grid inj.', 'CH4 mobility'], r[11:25]) if v]))
    withcap = [x for x in rows if x['mw'] is not None]
    op = [x for x in rows if x['status'] == 'Operational']
    opcap = sorted(x['mw'] for x in op if x['mw'] is not None)
    median = opcap[len(opcap) // 2] if len(opcap) % 2 else (opcap[len(opcap) // 2 - 1] + opcap[len(opcap) // 2]) / 2
    big = [x for x in withcap if x['mw'] >= 100]
    bigop = [x for x in big if x['status'] == 'Operational']
    off = [x for x in withcap if x['ded'] == 'Offshore wind']
    off100 = [x for x in off if x['mw'] >= 100]
    off1g = [x for x in off if x['mw'] >= 1000]
    out = [
        ('electrolysis projects, all statuses', len(rows)),
        ('  of which with capacity (MWel) recorded', len(withcap)),
        ('operational projects', len(op)),
        ('  of which with capacity recorded', len(opcap)),
        ('  total capacity of operational projects with capacity, MWel', round(sum(opcap), 1)),
        ('  median capacity of operational projects, MWel', round(median, 2)),
        ('projects >= 100 MWel', len(big)),
        ('  of which operational', len(bigop)),
        ('  operational >= 100 MWel: dedicated renewable power', sum(1 for x in bigop if x['ptype'] == 'Dedicated renewable')),
        ('  operational >= 100 MWel: power type not recorded', sum(1 for x in bigop if x['ptype'] != 'Dedicated renewable')),
        ('offshore-wind-dedicated projects with capacity recorded', len(off)),
        ('  of which >= 100 MWel', len(off100)),
        ('    operational', sum(1 for x in off100 if x['status'] == 'Operational')),
        ('    FID/Construction', sum(1 for x in off100 if x['status'] == 'FID/Construction')),
        ('  of which >= 1,000 MWel', len(off1g)),
        ('    FID/Construction or operational', sum(1 for x in off1g if x['status'] in ('FID/Construction', 'Operational'))),
    ]
    with open(os.path.join(HERE, 'electrolysis_summary_2026-06.csv'), 'w', newline='', encoding='utf-8-sig') as f:
        w = csv.writer(f)
        w.writerow(['statistic', 'value', 'filter'])
        flt = 'Technology in {ALK, PEM, AEM, SOEC, Other Electrolysis/Other electrolysis, Electrolysis}; confidential-source aggregate rows excluded'
        for k, v in out:
            w.writerow([k.strip(), v, flt])
        w.writerow([])
        w.writerow(['operational projects >= 100 MWel', 'IEA ref', 'country', 'power type', 'renewable type', 'MWel', 'end uses (IEA)'])
    with open(os.path.join(HERE, 'electrolysis_summary_2026-06.csv'), 'a', newline='', encoding='utf-8-sig') as f:
        w = csv.writer(f)
        for x in sorted(bigop, key=lambda x: -x['mw']):
            w.writerow([x['name'], x['ref'], x['country'], x['ptype'], x['ded'], round(x['mw'], 1), '; '.join(x['use'])])
    for k, v in out:
        print(f'{k:70s} {v}')


if __name__ == '__main__':
    main()
