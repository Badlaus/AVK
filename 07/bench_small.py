import csv
import os
import random
import statistics
import subprocess

from array import array
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

N = 1000000

functions = ["absdiff", "relu", "max"]
versions = ["if", "ternary", "mask"]
orders = ["random", "predictable", "alternating"]

Path("data").mkdir(exist_ok=True)
Path("measurements").mkdir(exist_ok=True)

raw = []
summary = []

for fi, name in enumerate(functions):
    for order in orders:
        rng = random.Random(12345)
        data = array("i")
        expected = 0

        for i in range(N):
            x = rng.randint(-1000, 1000)
            y = rng.randint(-1000, 1000)

            if order != "random":
                positive = (
                    order == "predictable" or i % 2 == 0
                )

                if name == "relu":
                    x = abs(x) + 1

                    if not positive:
                        x = -x
                else:
                    low, high = sorted((x, y))

                    if low == high:
                        high += 1

                    if name == "absdiff":
                        x, y = (low, high) if positive else (high, low)
                    else:
                        x, y = (high, low) if positive else (low, high)

            data.extend([x, y])

            if name == "absdiff":
                expected += abs(x - y)
            elif name == "relu":
                expected += max(x, 0)
            else:
                expected += max(x, y)

        path = Path(f"data/small-{name}-{order}.bin")

        with path.open("wb") as f:
            data.tofile(f)

        for vi, version in enumerate(versions):
            command = [
                "taskset", "-c", "2", "./small_bench",
                str(fi), str(vi), str(path), str(N)
            ]

            output = subprocess.check_output(
                command + ["4", "7"], text=True
            )

            times = []

            for line in output.splitlines():
                run, ns, checksum = line.split(",")

                assert int(checksum) == expected

                times.append(float(ns))

                raw.append([
                    name, order, version,
                    run, ns, checksum
                ])

            median = statistics.median(times)

            perf_file = Path(
                f"measurements/small-{name}-{order}-{version}.csv"
            )

            subprocess.run(
                [
                    "taskset", "-c", "2",
                    "perf", "stat", "-r", "5",
                    "-x", ";",
                    "-e", "cycles,branches,branch-misses",
                    "-o", str(perf_file)
                ] + command[3:] + ["100", "1"],
                env=dict(os.environ, LC_ALL="C"),
                stdout=subprocess.DEVNULL,
                check=True
            )

            counters = {}

            for line in perf_file.read_text().splitlines():
                fields = line.split(";")

                if len(fields) >= 3:
                    event = fields[2].strip().split(":")[0]

                    if event in ["cycles", "branches", "branch-misses"]:
                        counters[event] = float(fields[0])

            summary.append([
                name, order, version, median,
                counters["cycles"],
                counters["branches"],
                counters["branch-misses"]
            ])

            print(name, order, version, median, flush=True)

with open("measurements/small-raw.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "function", "order", "version",
        "run", "ns_per_call", "checksum"
    ])
    writer.writerows(raw)

with open("measurements/small-median.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "function", "order", "version",
        "ns_per_call", "cycles", "branches", "branch_misses"
    ])
    writer.writerows(summary)

fig, axes = plt.subplots(1, 3, figsize=(15, 5))

width = 0.25

for ax, name in zip(axes, functions):
    for vi, version in enumerate(versions):
        values = [
            next(
                r[3] for r in summary
                if r[0] == name
                and r[1] == order
                and r[2] == version
            )
            for order in orders
        ]

        positions = [
            i + (vi - 1) * width
            for i in range(len(orders))
        ]

        ax.bar(positions, values, width=width,
               label=version)

    ax.set_title(name)
    ax.set_xticks(range(len(orders)), orders)
    ax.set_ylabel("Time, ns/call")
    ax.legend()
    ax.grid(axis="y", alpha=0.3)

fig.tight_layout()
fig.savefig("measurements/small-branches.png", dpi=200)

print("All checks passed")
