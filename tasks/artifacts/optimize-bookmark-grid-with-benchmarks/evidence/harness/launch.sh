#!/bin/bash
set -euo pipefail
perf_root=${SEAHORSE_GRID_EXPERIMENT_DIR:-/tmp/seahorse-grid-perf.pIQRnm}
variant=$1
app="$perf_root/$variant/Seahorse.app"
log_file=$2
/usr/bin/open -n "$app" --stdout "$log_file.stdout" --stderr "$log_file.stderr" --args -seahorseGridBenchmarkRoot "$perf_root/fixture" -seahorseGridBenchmarkRun "$log_file" -grid_column_count 5 -ApplePersistenceIgnoreState YES -appearance_mode Dark
for attempt in $(seq 1 40); do
    pid=$(pgrep -f "^(/private)?$app/Contents/MacOS/Seahorse " | head -1 || true)
    if [[ -n $pid ]]; then
        printf '%s\n' "$pid"
        exit
    fi
    sleep 0.25
done
printf 'No executable from %s started\n' "$app" >&2
exit 1
