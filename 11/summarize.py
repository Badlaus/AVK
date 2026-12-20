"""Проверить законченную серию и вывести медианы в CSV."""
import csv
import re
import sys
from pathlib import Path
from statistics import median

root = Path(sys.argv[1])
raw = {}
if root.is_file():
    with root.open(newline="") as source:
        for record in csv.DictReader(source):
            raw[root / record["case"]] = record
elif not (root / "finished.txt").is_file():
    sys.exit("Серия не завершена")

def read_result(folder, filename):
    if root.is_file():
        field = "stdout" if filename == "stdout.txt" else "perf_counter"
        return raw[folder][field]
    return (folder / filename).read_text()


blocks = [7, 16, 32, 64, 78, 93, 128, 256, 330, 404, 511]
cases = {
    "transpose": ["naive", *(f"block_{b}" for b in blocks), "rec"],
    "matmul": ["ijk", "ikj"],
    "points": ["aos_x", "soa_x", "aos_all", "soa_all"],
}
for size in ["4KiB", "256KiB", "64MiB"]:
    cases[f"align/{size}"] = ["aligned", "shift4"]

out = csv.writer(sys.stdout, lineterminator="\n")
out.writerow(["test", "variant", "median_ms", "cache_misses", "estimated_bytes", "dram_loads"])
results = {}
for test, variants in cases.items():
    for variant in variants:
        times = []
        counts = []
        events = [""] if test.startswith("align/") else ["cache_misses", "mem_load_dram"]
        for event in events:
            values = []
            for rep in range(1, 4):
                folder = root / test / variant / event / f"rep{rep}"
                row = dict(item.split("=") for item in read_result(folder, "stdout.txt").split())
                times.append(int(row["time_ns"]))
                key = variant.split("_")[1] if test == "points" else test
                value = row.get("checksum", row.get("result"))
                if not value or row.get("valid", "1") != "1" or results.setdefault(key, value) != value:
                    sys.exit(f"Ошибка результата в {folder}")
                if event:
                    match = re.search(r"^\s*([0-9,]+)\s+cpu_core/", read_result(folder, "perf.txt"), re.M)
                    if not match:
                        sys.exit(f"Нет значения perf в {folder}")
                    values.append(int(match[1].replace(",", "")))
            if values:
                counts.append(median(values))
        stats = [counts[0], counts[0] * 64, counts[1]] if counts else [""] * 3
        out.writerow([test, variant, f"{median(times) / 1e6:.4f}", *stats])
