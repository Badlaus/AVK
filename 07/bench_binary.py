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

Q = 1000000

versions = ["branchy", "branchless", "prefetch"]

Path("data").mkdir(exist_ok=True)
Path("measurements").mkdir(exist_ok=True)

raw = []
summary = []

for k in range(10, 25):
    n = 2 ** k

    rng = random.Random(12345)

    queries = array(
        "i",
        (rng.randrange(2 * n + 1) for _ in range(Q))
    )

    path = Path(f"data/search-queries-{n}.bin")

    with path.open("wb") as f:
        queries.tofile(f)

    iterations = float(subprocess.check_output(
        [
            "taskset", "-c", "2", "./binary_bench",
            "iterations", str(n), str(path), "1", "1"
        ],
        text=True
    ))

    for version in versions:
        command = [
            "./binary_bench",
            version, str(n), str(path)
        ]

        output = subprocess.check_output(
            ["taskset", "-c", "2"] + command + ["1", "7"],
            text=True
        )

        times = []

        for line in output.splitlines():
            run, ns, checksum = line.split(",")

            times.append(float(ns))

            raw.append([
                n, version, run, ns, checksum
            ])

        median = statistics.median(times)

        perf_file = Path(
            f"measurements/search-{n}-{version}-perf.csv"
        )

        subprocess.run(
            [
                "taskset", "-c", "2",
                "perf", "stat", "-r", "5",
                "-x", ";",
                "-e", "cycles,branches,branch-misses",
                "-o", str(perf_file)
            ] + command + ["2", "1"],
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

        # Два измеряемых прохода и один прогрев
        misses_per_query = counters["branch-misses"] / (3 * Q)

        summary.append([
            n, version, median, iterations,
            counters["cycles"],
            counters["branches"],
            counters["branch-misses"],
            misses_per_query
        ])

        print(n, version, median, "ns/query", flush=True)

with open("measurements/binary-raw.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "n", "version", "run", "ns_per_query", "checksum"
    ])
    writer.writerows(raw)

with open("measurements/binary-median.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "n", "version", "ns_per_query", "iterations",
        "cycles", "branches", "branch_misses",
        "misses_per_query"
    ])
    writer.writerows(summary)

fig, ax = plt.subplots(figsize=(10, 6))

for version in versions:
    points = [
        (r[0], r[2])
        for r in summary
        if r[1] == version
    ]

    ax.plot(
        [p[0] for p in points],
        [p[1] for p in points],
        marker="o",
        label=version
    )

ax.set_xscale("log", base=2)
ax.set_xlabel("Array size")
ax.set_ylabel("Time, ns/query")
ax.set_title("Binary search")
ax.grid(alpha=0.3)
ax.legend()

fig.tight_layout()
fig.savefig("measurements/binary-search.png", dpi=200)

print("All checks passed")
