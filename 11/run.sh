#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

BIN="$(mktemp -d /tmp/avk11.XXXXXXXX)/cache_friendly"
GCC_FLAGS=(-O3 -march=native -fno-loop-interchange -Wall -Wextra)
CACHE_EVENT="cpu_core/cache-misses/u"
DRAM_EVENT="cpu_core/mem_load_l3_miss_retired.local_dram/u"

gcc "${GCC_FLAGS[@]}" cache_friendly.c -lm -o "$BIN"

mkdir -p measurements
RUN_DIR="$(mktemp -d "measurements/run_$(date -u +%Y%m%dT%H%M%SZ)_XXXXXX")"
mkdir -p "$RUN_DIR/checks" "$RUN_DIR/calibration"

save_cmd() {
    local dest="$1"
    shift
    printf '%q ' "$@" > "$dest"
    printf '\n' >> "$dest"
}

save_cmd "$RUN_DIR/build_cmd.txt" gcc "${GCC_FLAGS[@]}" cache_friendly.c -lm -o "$BIN"

{
    printf 'utc_start=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'kernel=%s\n' "$(uname -srvmo)"
    printf 'gcc=%s\n' "$(gcc --version | head -n 1)"
    printf 'perf=%s\n' "$(perf --version)"
    printf 'perf_event_paranoid=%s\n' "$(cat /proc/sys/kernel/perf_event_paranoid)"
    printf 'gcc_flags=%s\n' "${GCC_FLAGS[*]}"
    printf 'pinned_cpu=0\n'
    for i in 0 1 2 3; do
        printf 'cpu0_cache_index%d=level:%s type:%s size:%s line:%s\n' "$i" \
            "$(cat /sys/devices/system/cpu/cpu0/cache/index${i}/level)" \
            "$(cat /sys/devices/system/cpu/cpu0/cache/index${i}/type)" \
            "$(cat /sys/devices/system/cpu/cpu0/cache/index${i}/size)" \
            "$(cat /sys/devices/system/cpu/cpu0/cache/index${i}/coherency_line_size)"
    done
    printf 'cpu_model=%s\n' "$(lscpu | awk -F: '/Model name/{sub(/^[[:space:]]+/, "", $2); print $2; exit}')"
} > "$RUN_DIR/environment.txt"

# Correctness checks must finish before any measurement.
taskset -c 0 "$BIN" transpose check > "$RUN_DIR/checks/transpose.txt" 2>&1
taskset -c 0 "$BIN" matmul check > "$RUN_DIR/checks/matmul.txt" 2>&1
taskset -c 0 "$BIN" points check > "$RUN_DIR/checks/points.txt" 2>&1
taskset -c 0 "$BIN" align check > "$RUN_DIR/checks/align.txt" 2>&1
taskset -c 0 "$BIN" structs > "$RUN_DIR/checks/structs.txt" 2>&1

run_perf_into() {
    local outdir="$1"
    local event="$2"
    shift 2
    mkdir -p "$outdir"
    local cmd=(taskset -c 0 perf stat -e "$event" -- "$BIN" "$@")
    save_cmd "$outdir/cmd.txt" "${cmd[@]}"
    LC_ALL=C "${cmd[@]}" > "$outdir/stdout.txt" 2> "$outdir/perf.txt"
}

event_count() {
    local file="$1"
    local event="$2"
    awk -v ev="$event" 'index($0, ev) && $1 ~ /^[0-9]/ {gsub(",", "", $1); print $1; exit}' "$file"
}

# Probe the requested -D -1 mode. On this kernel perf opens a parent-created
# disabled event and child prctl() cannot enable it; keep the raw proof.
perf_probe_delay_cmd=(taskset -c 0 perf stat -e "$CACHE_EVENT" -D -1 -- "$BIN" perf-check 67108864)
save_cmd "$RUN_DIR/calibration/cache_delay_minus1_cmd.txt" "${perf_probe_delay_cmd[@]}"
LC_ALL=C "${perf_probe_delay_cmd[@]}" \
    > "$RUN_DIR/calibration/cache_delay_minus1_stdout.txt" \
    2> "$RUN_DIR/calibration/cache_delay_minus1_perf.txt"

# Working mode: perf starts enabled, the program disables counters at main()
# entry, initializes buffers, and brackets only the measured kernel with prctl.
run_perf_into "$RUN_DIR/calibration/cache_active" "$CACHE_EVENT" perf-check 67108864
run_perf_into "$RUN_DIR/calibration/dram_active" "$DRAM_EVENT" perf-check 67108864

cache_probe_count="$(event_count "$RUN_DIR/calibration/cache_active/perf.txt" "$CACHE_EVENT" || true)"
dram_probe_count="$(event_count "$RUN_DIR/calibration/dram_active/perf.txt" "$DRAM_EVENT" || true)"
if [[ -z "$cache_probe_count" || "$cache_probe_count" -le 0 ]]; then
    printf 'cache-misses counter did not produce a nonzero value\n' >&2
    exit 1
fi
if [[ -z "$dram_probe_count" || "$dram_probe_count" -le 0 ]]; then
    printf 'DRAM counter did not produce a nonzero value\n' >&2
    exit 1
fi

{
    printf 'delay_probe_output=cache_delay_minus1_perf.txt\n'
    printf 'working_mode=perf_stat_active_plus_initial_prctl_disable_and_prctl_around_kernel\n'
    printf 'cache_probe_count=%s\n' "$cache_probe_count"
    printf 'dram_probe_count=%s\n' "$dram_probe_count"
} > "$RUN_DIR/calibration/result.txt"

measure_perf_experiment() {
    local outbase="$1"
    shift
    local rep
    for rep in 1 2 3; do
        run_perf_into "$outbase/cache_misses/rep${rep}" "$CACHE_EVENT" "$@"
        run_perf_into "$outbase/mem_load_dram/rep${rep}" "$DRAM_EVENT" "$@"
    done
}

# 1. Transpose, n=4096. Block sizes include course bounds and requested values.
measure_perf_experiment "$RUN_DIR/transpose/naive" transpose naive 4096
for b in 7 16 32 64 78 93 128 256 330 404 511; do
    measure_perf_experiment "$RUN_DIR/transpose/block_${b}" transpose block 4096 "$b"
done
measure_perf_experiment "$RUN_DIR/transpose/rec" transpose rec 4096

# 2. Matrix multiplication, fixed double [768][768] arrays, n=768.
measure_perf_experiment "$RUN_DIR/matmul/ijk" matmul ijk
measure_perf_experiment "$RUN_DIR/matmul/ikj" matmul ikj

# 3. AoS / SoA, 10^7 points.
for variant in aos_x soa_x aos_all soa_all; do
    measure_perf_experiment "$RUN_DIR/points/${variant}" points "$variant" 10000000
done

# 4. aligned_alloc(64) vs shift by 4 bytes, without perf counters.
measure_align_size() {
    local label="$1"
    local n="$2"
    local reps="$3"
    local rep
    local mode
    for rep in 1 2 3; do
        for mode in aligned shift4; do
            local outdir="$RUN_DIR/align/${label}/${mode}/rep${rep}"
            mkdir -p "$outdir"
            local cmd=(taskset -c 0 "$BIN" align "$n" "$reps" "$mode")
            save_cmd "$outdir/cmd.txt" "${cmd[@]}"
            "${cmd[@]}" > "$outdir/stdout.txt" 2> "$outdir/stderr.txt"
        done
    done
}

# 4 KiB and 256 KiB per array fit L1d and L2; 64 MiB per array exceed L3.
measure_align_size 4KiB 1024 100000
measure_align_size 256KiB 65536 2000
measure_align_size 64MiB 16777216 2

printf 'utc_finish=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$RUN_DIR/finished.txt"
printf 'raw measurements saved to %s\n' "$RUN_DIR"
