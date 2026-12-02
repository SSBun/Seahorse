#!/bin/bash
set -euo pipefail
perf_root=$1
variant=$2
run=$3
cd "$perf_root"
codesign --verify "$variant/Seahorse.app"
cp fixture/Data/items.json posters-items-original.json
restore_fixture() {
    cp posters-items-original.json fixture/Data/items.json
}
trap restore_fixture EXIT
python3 - fixture/Data/items.json <<'PY'
import json
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
items = json.loads(path.read_bytes())
for number in (126, 130, 135, 140, 145, 150):
    items[number - 1]['bookmark']['metadata'] = {'imageURL': 'grid-benchmark-local-poster.jpg'}
path.write_text(json.dumps(items))
PY
/bin/bash "$perf_root/run.sh" "$variant" "$run" proof
