import csv
import json
import pathlib
import statistics
import subprocess
import sys

root = pathlib.Path(__file__).parent
rows = []
for path in map(pathlib.Path, sys.argv[1:]):
    if path.stat().st_size == 0:
        continue
    row = json.loads(subprocess.check_output([sys.executable, str(root / 'analyze.py'), str(path)]))
    if (row['window'] != [1733, 1138] or row['appears'] is None or row['appears'] < 190
            or abs(row['distance'] - 9560) > 100 or row['driver_distance'] != row['distance']):
        raise SystemExit(f'Invalid workload {row}')
    rows.append(row)
columns = ['p95_ms', 'p99_ms', 'max_ms', 'long_25', 'long_50', 'frames_per_s', 'main_cpu_ms',
           'after_scroll_images', 'after_scroll_image_average_max_ms', 'after_scroll_image_max_ms', 'image_failures',
           'disk_hits', 'driver_distance', 'appears', 'elapsed_ms']
writer = csv.DictWriter(sys.stdout, fieldnames=['run', *columns], extrasaction='ignore')
writer.writeheader()
writer.writerows(rows)
for variant in sorted({x['run'].split('-paired-')[0] for x in rows}):
    selected = [row for row in rows if row['run'].startswith(variant + '-')]
    stats = {name: round(statistics.median([row[name] for row in selected]), 3) for name in columns}
    print(variant, len(selected), stats, file=sys.stderr)
