#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"

result_dir="${1:-measurements}"
mkdir -p -- "$result_dir"

for file in \
    "$result_dir/stride.csv" \
    "$result_dir/assoc.csv" \
    "$result_dir/chase.csv" \
    "$result_dir/pages.txt"
do
    if [[ -e "$file" ]]; then
        echo "Файл $file уже существует; запуск остановлен." >&2
        exit 1
    fi
done

tmpdir=$(mktemp -d)

cflags=(-O3 -march=native -Wall -Wextra)
gcc "${cflags[@]}" stride.c -o "$tmpdir/stride"
gcc "${cflags[@]}" assoc.c -o "$tmpdir/assoc"
gcc "${cflags[@]}" chase.c -o "$tmpdir/chase"

{
    echo "CPU model: $(lscpu | sed -n 's/^Model name:[[:space:]]*//p' | head -n 1)"
    echo "gcc --version: $(gcc --version | sed -n '1p')"
    echo "gcc flags: ${cflags[*]}"
    echo "THP mode:"
    cat /sys/kernel/mm/transparent_hugepage/enabled
    echo "Page sizes:"
    echo "base: $(getconf PAGESIZE) bytes"
    grep -E '^(Hugepagesize|AnonHugePages):' /proc/meminfo || true
    if [[ -r /sys/kernel/mm/transparent_hugepage/hpage_pmd_size ]]; then
        echo "THP PMD: $(cat /sys/kernel/mm/transparent_hugepage/hpage_pmd_size) bytes"
    fi
    echo "lscpu -C -B:"
    lscpu -C -B
    echo "chase stderr:"
} > "$result_dir/pages.txt"

taskset -c 0 "$tmpdir/stride" > "$result_dir/stride.csv"
taskset -c 0 "$tmpdir/assoc" > "$result_dir/assoc.csv"
taskset -c 0 "$tmpdir/chase" > "$result_dir/chase.csv" 2>> "$result_dir/pages.txt"
