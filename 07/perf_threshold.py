import csv
import os
import subprocess

from pathlib import Path

directory = Path("measurements/threshold-perf")
directory.mkdir(parents=True, exist_ok=True)

events = ["task-clock", "cycles", "branches", "branch-misses"]
env = dict(os.environ, LC_ALL="C")

rows = []

for n in [1000, 1000000]:
    repeats = 100000 if n == 1000 else 100

    for order in ["random", "sorted"]:
        for p in [0, 50, 100]:
            for version in ["if", "ternary", "mul", "all"]:

                output = directory / f"{n}-{order}-{p}-{version}.csv"

                subprocess.run(
                    [
                        "taskset", "-c", "2",
                        "perf", "stat", "-r", "5",
                        "-x", ";",
                        "-e", ",".join(events),
                        "-o", str(output),
                        "./threshold_bench",
                        version,
                        f"data/{order}-{n}.bin",
                        str(n), str(p),
                        str(repeats), "1"
                    ],
                    stdout=subprocess.DEVNULL,
                    env=env,
                    check=True
                )

                counters = {}

                for line in output.read_text().splitlines():
                    fields = line.split(";")

                    if len(fields) >= 3:
                        event = fields[2].strip().split(":")[0]

                        if event in events:
                            counters[event] = float(fields[0])

                rows.append([
                    n, order, p, version,
                    counters["task-clock"],
                    counters["cycles"],
                    counters["branches"],
                    counters["branch-misses"]
                ])

                print(n, order, p, version, "OK", flush=True)

with open("measurements/threshold-perf.csv", "w") as f:
    writer = csv.writer(f)

    writer.writerow([
        "n", "order", "p", "version",
        "task_clock_ms", "cycles",
        "branches", "branch_misses"
    ])

    writer.writerows(rows)
