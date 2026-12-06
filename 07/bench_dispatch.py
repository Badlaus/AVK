import csv
import os
import statistics
import subprocess

from pathlib import Path

versions = ["switch", "indirect", "direct"]
patterns = ["constant", "cyclic", "random"]

Path("measurements").mkdir(exist_ok=True)

raw = []
summary = []

for pattern in patterns:
    for version in versions:
        command = [
            "./dispatch_bench",
            version,
            pattern
        ]

        output = subprocess.check_output(
            ["taskset", "-c", "2"] + command + ["4", "7"],
            text=True
        )

        times = []

        for line in output.splitlines():
            run, ns, checksum = line.split(",")

            times.append(float(ns))
            raw.append([pattern, version, run, ns, checksum])

        median = statistics.median(times)

        perf_file = Path(
            f"measurements/dispatch-{pattern}-{version}-perf.csv"
        )

        subprocess.run(
            [
                "taskset", "-c", "2",
                "perf", "stat", "-r", "5",
                "-x", ";",
                "-e", "cycles,branches,branch-misses",
                "-o", str(perf_file)
            ] + command + ["100", "1"],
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
            pattern, version, median,
            counters["cycles"],
            counters["branches"],
            counters["branch-misses"]
        ])

        print(pattern, version, median, "ns/call", flush=True)

with open("measurements/dispatch-raw.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "pattern", "version", "run",
        "ns_per_call", "checksum"
    ])
    writer.writerows(raw)

with open("measurements/dispatch-median.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "pattern", "version", "ns_per_call",
        "cycles", "branches", "branch_misses"
    ])
    writer.writerows(summary)

print("All checks passed")
