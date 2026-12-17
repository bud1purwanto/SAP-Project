"""Print the baseline summary or the before/after comparison as Markdown."""
from collections import Counter
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent
CASES = json.loads((ROOT / 'cases.json').read_text())
KEY = (1, 2, 3, 7, 8, 11, 13)
FIELDS = {
    'Limit': (4, 5),
    'Method': (6,),
    'Value/New Value': (9, 10),
    'Lot/Detail lainnya': (12, 14, 15, 16, 17),
}


def load(phase, delivery):
    path = ROOT / phase / f'{delivery}.txt'
    if not path.exists():
        return None
    lines = [tuple(cell.strip() for cell in line.split('|'))
             for line in path.read_text().splitlines()]
    alv = [row for row in lines if row[0] == 'A']
    if any(len(row) != 20 or row[1] != delivery for row in alv):
        raise ValueError(f'Unexpected ALV format: {path}')
    if lines[-1] != ('END', str(len(alv))):
        raise ValueError(f'Incomplete snapshot: {path}')
    return alv, [row for row in lines if row[0] == 'D'], [
        row for row in lines if row[0] == 'L'
    ]


def project(rows, columns):
    return Counter(tuple(row[i] for i in columns) for row in rows)


def differences(before, after):
    return max(sum((before - after).values()), sum((after - before).values()))


def log_counts(logs):
    groups = Counter(row[1:4] for row in logs)
    return sum(n == 1 for n in groups.values()), sum(n > 1 for n in groups.values())


def hotspot_errors(rows):
    counts = [row for row in rows if row[18]]
    if not counts:
        return 'N/A'
    return sum(int(row[19]) != int(int(row[18]) > 1 and bool(row[10])) for row in counts)


def table(comparison):
    if comparison:
        print('| DO | Baris sebelum → sesudah | Kunci ALV | Limit | Method | Value/New Value | Lot/Detail lainnya | ZQM002 | Log override | Style tidak cocok |')
        print('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|')
    else:
        print('| DO | Skenario | MIC ZQM002 | Baris ZQM003 | New Value terisi | Kunci log 1x | Kunci log 2+ |')
        print('|---|---|---:|---:|---:|---:|---:|')
    totals = Counter()
    for delivery, scenarios in CASES.items():
        before = load('before', delivery)
        after = load('after', delivery) if comparison else None
        if before is None or (comparison and after is None):
            print(f'| `{delivery}` | Snapshot belum lengkap |' + ' — |' * (8 if comparison else 5))
            continue
        rows, coa, logs = before
        totals.update(captured=1, rows=len(rows), coa=len(coa), empty=not rows)
        if comparison:
            new_rows, new_coa, new_logs = after
            changes = [differences(project(rows, KEY + columns),
                                   project(new_rows, KEY + columns))
                       for columns in ((), *FIELDS.values())]
            cells = [f'{len(rows)} → {len(new_rows)}', *changes,
                     differences(Counter(coa), Counter(new_coa)),
                     differences(Counter(logs), Counter(new_logs)),
                     hotspot_errors(new_rows)]
        else:
            cells = [', '.join(scenarios), len(coa), len(rows),
                     sum(bool(row[10]) for row in rows), *log_counts(logs)]
        print('| ' + ' | '.join(map(str, [f'`{delivery}`', *cells])) + ' |')
    if not comparison:
        print(f'\nSnapshot {totals["captured"]}/{len(CASES)} DO. '
              f'{totals["rows"]:,} baris ZQM003, {totals["coa"]:,} baris ZQM002, '
              f'{totals["empty"]} DO kosong.'.replace(',', '.'))


if __name__ == '__main__':
    table('--compare' in sys.argv[1:])
