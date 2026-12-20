"""Subtract each controller's background rate using its perf active time."""
import csv
from pathlib import Path
from statistics import median
import sys

root = Path(sys.argv[1])
writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["rep", "mode", "time_ms", "total_MiB", "background_MiB", "net_MiB", "net_bytes"])
rows = {"ijk": [], "ikj": []}
for rep in range(1, 4):
    for mode in ("idle", "ijk", "ikj"):
        lines = (root / f"{rep}-{mode}.txt").read_text().splitlines()
        name, ns, checksum = lines[-1].split(",")
        if name != mode or int(checksum) != (0 if mode == "idle" else 42):
            sys.exit("Invalid checksum or mode")
        readings = {}
        for line in lines:
            if ";MiB;" in line:
                value, _, event, active, pct, *_ = line.split(";")
                if float(pct) != 100 or float(value) <= 0 or int(active) <= 0:
                    sys.exit("Incomplete perf measurement")
                readings[event] = (float(value), int(active))
        if set(readings) != {f"uncore_imc_free_running_{i}/data_read/" for i in (0, 1)}:
            sys.exit("Missing controller")
        if mode == "idle":
            rates = {k: v / t for k, (v, t) in readings.items()}
            continue
        total = sum(v for v, t in readings.values())
        bg = sum(rates[k] * t for k, (v, t) in readings.items())
        net = total - bg
        row = [int(ns) / 1e6, total, bg, net, net * 2**20]
        rows[mode].append(row)
        writer.writerow([rep, mode, *(round(x, 3) for x in row[:-1]), round(row[-1])])
for mode, samples in rows.items():
    row = list(map(median, zip(*samples)))
    writer.writerow(["median", mode, *(round(x, 3) for x in row[:-1]), round(row[-1])])
