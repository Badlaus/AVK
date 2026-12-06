import csv
import random
import statistics
import subprocess

from array import array
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

Path("data").mkdir(exist_ok=True)
Path("measurements").mkdir(exist_ok=True)

versions = ["if", "ternary", "mul", "all"]
sizes = [1000, 1000000]

raw = []
medians = []

for n in sizes:
    rng = random.Random(12345)
    values = [rng.randrange(100) for _ in range(n)]

    for order in ["random", "sorted"]:
        data = values if order == "random" else sorted(values)
        path = Path(f"data/{order}-{n}.bin")

        with path.open("wb") as f:
            array("i", data).tofile(f)

        repeats = 1000 if n == 1000 else 4

        for p in range(0, 101, 5):
            expected = sum(x for x in data if x < p)

            for version in versions:
                output = subprocess.check_output(
                    [
                        "taskset", "-c", "2", "./threshold_bench",
                        version, str(path), str(n), str(p),
                        str(repeats), "7"
                    ],
                    text=True
                )

                times = []

                for line in output.splitlines():
                    run, ns, checksum = line.split(",")

                    target = sum(data) if version == "all" else expected
                    assert int(checksum) == target

                    times.append(float(ns))
                    raw.append([n, order, p, version, run, ns, checksum])

                medians.append(
                    [n, order, p, version, statistics.median(times)]
                )

        print(f"Completed: N={n}, {order}", flush=True)

with open("measurements/threshold-raw.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow(["n", "order", "p", "version",
                     "run", "ns_per_element", "checksum"])
    writer.writerows(raw)

with open("measurements/threshold-median.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow(["n", "order", "p", "version", "ns_per_element"])
    writer.writerows(medians)

fig, axes = plt.subplots(2, 2, figsize=(13, 8))

for row, n in enumerate(sizes):
    for col, order in enumerate(["random", "sorted"]):
        ax = axes[row][col]

        for version in versions:
            points = [
                (r[2], r[4]) for r in medians
                if r[0] == n and r[1] == order and r[3] == version
            ]

            ax.plot(
                [p[0] for p in points],
                [p[1] for p in points],
                marker=".",
                label=version
            )

        ax.set_title(f"N={n}, {order}")
        ax.set_xlabel("Threshold P")
        ax.set_ylabel("Time, ns/element")
        ax.grid(alpha=0.3)
        ax.legend()

fig.tight_layout()
fig.savefig("measurements/branch-time.png", dpi=200)

print("All checks passed")
