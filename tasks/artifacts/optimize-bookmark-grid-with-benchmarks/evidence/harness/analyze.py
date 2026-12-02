import collections
import datetime
import json
import math
import pathlib
import re
import statistics
import sys
import xml.etree.ElementTree as ET


def percentile(values, p):
    return sorted(values)[math.ceil(len(values) * p) - 1]


def fields(line):
    return dict(re.findall(r'(\w+)=([\w.-]+)', line))


def trial(path):
    payload = json.loads(path.read_bytes())
    start = payload['scroll_start_ticks']
    end = payload['scroll_end_ticks']
    conversion = payload['numer'] / payload['denom'] / 1e6
    frames = sorted(set(t for t in payload['display_ticks'] if start <= t <= end))
    gaps = [(b - a) * conversion for a, b in zip(frames, frames[1:])]
    log = path.with_suffix('.log').read_text().splitlines()
    scrolls = [fields(line) for line in log if 'list_perf scroll_end mode=grid' in line]
    summaries = [fields(line) for line in log if 'list_perf scroll_summary mode=grid' in line]
    last_scroll_end = max((i for i, line in enumerate(log) if 'list_perf scroll_end mode=grid' in line), default=len(log))
    images = [fields(line) for line in log if 'list_perf image_summary' in line]
    settled_images = [fields(line) for line in log[last_scroll_end + 1:] if 'list_perf image_summary' in line]
    return dict(run=path.stem, window=payload['window'], frames=len(frames), p95_ms=round(percentile(gaps, .95), 2) if gaps else None,
                p99_ms=round(percentile(gaps, .99), 2) if gaps else None, max_ms=round(max(gaps), 2) if gaps else None,
                long_25=sum(gap > 25 for gap in gaps), long_50=sum(gap > 50 for gap in gaps),
                frames_per_s=round(len(frames) / ((end - start) * conversion) * 1000, 2),
                elapsed_ms=int(scrolls[-1]['elapsed_ms']) if scrolls else None,
                main_cpu_ms=float(scrolls[-1].get('main_cpu_ms', 'nan')) if scrolls else None,
                appears=int(scrolls[-1]['appeared']) if scrolls else None,
                distance=int(summaries[-1]['scroll_distance']) if summaries else None,
                driver_distance=payload.get('end_y', 0) - payload.get('start_y', 0),
                offset_gap_max_ms=int(summaries[-1]['scroll_max_gap_ms']) if summaries else None,
                after_scroll_images=sum(int(x['success']) for x in settled_images),
                after_scroll_disk=sum(int(x['cache_disk']) for x in settled_images),
                after_scroll_image_average_max_ms=max((int(x['avg_ms']) for x in settled_images if int(x['success']) or int(x['failure'])), default=None),
                after_scroll_image_max_ms=max((int(x['max_ms']) for x in settled_images if int(x['success']) or int(x['failure'])), default=None),
                disk_hits=sum(int(x['cache_disk']) for x in images), image_failures=sum(int(x['failure']) for x in images),
                image_average_max_ms=max((int(x['avg_ms']) for x in images if int(x['success']) or int(x['failure'])), default=None),
                image_max_ms=max((int(x['max_ms']) for x in images), default=None),
                image_moving_success=sum(int(x['completed_while_scrolling']) for x in images))


def profile(path):
    root = ET.parse(path)
    nodes = {element.get('id'): element for element in root.iter() if element.get('id')}
    def resolve(node):
        return nodes[node.get('ref')] if node.get('ref') else node
    categories = collections.Counter()
    leaves = collections.Counter()
    app_symbols = collections.Counter()
    total = 0
    measurement = None
    start_date = path.with_suffix('.start.txt')
    if start_date.exists():
        started_at = datetime.datetime.fromisoformat(start_date.read_text().strip())
        lines = path.with_suffix('.log').read_text().splitlines()
        first = next(line for line in lines if 'list_perf scroll_begin mode=grid' in line)
        last = next(line for line in lines if 'list_perf scroll_end mode=grid' in line)
        measurement = [(datetime.datetime.fromisoformat(line[:23]).replace(tzinfo=started_at.tzinfo) - started_at).total_seconds()
                       for line in [first, last]]
    for row in root.findall('.//row'):
        if measurement and not (measurement[0] <= int(resolve(row[0]).text) / 1e9 <= measurement[1]):
            continue
        if 'Main Thread' not in resolve(row[1]).get('fmt', ''):
            continue
        stack = [resolve(frame) for frame in resolve(row[6]) if frame.tag == 'frame']
        if not stack:
            continue
        names = [frame.get('name', '') for frame in stack]
        weight = int(resolve(row[5]).text)
        total += weight
        leaves[names[0]] += weight
        for symbol in set(n for n in names if 'StandardCardView' in n or 'ItemCollectionView' in n):
            app_symbols[symbol] += weight
        if any(re.search(r'Text|CoreText|NSAttributedString|NSFont|layoutGlyphs|HStack', n) for n in names):
            categories['text/layout'] += weight
        if any(re.search(r'Kingfisher|ImageIO|DiskStorage', n) for n in names):
            categories['image'] += weight
        if any(re.search(r'LazyVGrid|LazyLayout|LazyGrid', n) for n in names):
            categories['lazy grid'] += weight
        if any(re.search(r'AttributeGraph|AG::', n) for n in names):
            categories['SwiftUI attribute graph'] += weight
    return {'profile': str(path), 'main_ms': total / 1e6,
            'overlapping_samples_ms': {key: val/1e6 for key, val in categories.most_common()},
            'top_app_inclusive_ms': [(key, val/1e6) for key, val in app_symbols.most_common(15)],
            'top_self_ms': [(key, val/1e6) for key, val in leaves.most_common(12)]}


for arg in sys.argv[1:]:
    path = pathlib.Path(arg)
    print(json.dumps(profile(path) if path.suffix == '.xml' else trial(path), ensure_ascii=False, separators=(',', ':')))
