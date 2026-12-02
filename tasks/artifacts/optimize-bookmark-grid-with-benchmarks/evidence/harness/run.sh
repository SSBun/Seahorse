#!/bin/bash
set -euo pipefail
perf_root=${SEAHORSE_GRID_EXPERIMENT_DIR:-/tmp/seahorse-grid-perf.pIQRnm}
variant=$1
run=$2
profile=${3:-}
base="$perf_root/runs/$variant-$run"
mkdir -p "$perf_root/runs"
pid=$(/bin/bash "$perf_root/launch.sh" "$variant" "$base")
cleanup() {
    kill -TERM "$pid" 2>/dev/null || true
    if [[ -n ${logger_pid:-} ]]; then kill -TERM "$logger_pid" 2>/dev/null || true; fi
}
trap cleanup EXIT
/usr/bin/log stream --style compact --level info --predicate "processID == $pid AND category == \"performance\"" > "$base.log" 2>&1 &
logger_pid=$!
for attempt in $(seq 1 100); do
    if rg -q 'results=418 .*cancelled=false' "$base.log" && rg -q 'image_summary success=[1-9]' "$base.log"; then break; fi
    sleep 0.1
done
rg -q 'results=418 .*cancelled=false' "$base.log"
sleep 0.35
if [[ $profile == profile ]]; then
    xcrun xctrace record --template 'Time Profiler' --attach "$pid" --time-limit 10s --output "$base.trace" --no-prompt > "$base.trace.log" 2>&1 &
    tracer=$!
    for attempt in $(seq 1 100); do
        if rg -q 'Ctrl-C to stop' "$base.trace.log"; then break; fi
        sleep 0.1
    done
    sleep 0.6
fi
if [[ $profile != warm ]]; then
    "$perf_root/capture" "$pid" "$base" > "$base.json"
else
    touch "$base.trigger"
    for attempt in $(seq 1 160); do
        if [[ -s "$base.driver.json" ]]; then break; fi
        sleep 0.1
    done
    [[ -s "$base.driver.json" ]]
fi
sleep 1.6
if [[ $profile == profile ]]; then
    wait "$tracer"
fi
rg -n 'scroll_end|scroll_summary|image_summary' "$base.log" | tail -12
