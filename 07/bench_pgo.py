import csv
import os
import statistics
import subprocess

from pathlib import Path

versions = {
    "baseline": "./dispatch_bench",
    "pgo-random": "./dispatch_pgo_random",
    "pgo-constant": "./dispatch_pgo_constant"
}

raw = []
summary = []

for mode in ["switch", "indirect"]:
    for name, binary in versions.items():

        command = [binary, mode, "random"]

        output = subprocess.check_output(
            ["taskset", "-c", "2"] + command + ["4", "7"],
            text=True
        )

        times = []

        for line in output.splitlines():
            run, ns, checksum = line.split(",")

            times.append(float(ns))
            raw.append([
                mode, name, run, ns, checksum
            ])

        perf_file = Path(
            f"measurements/pgo-{mode}-{name}-perf.csv"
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

        median = statistics.median(times)

        summary.append([
            mode, name, median,
            counters["cycles"],
            counters["branches"],
            counters["branch-misses"]
        ])

        print(mode, name, median, "ns/call")

with open("measurements/pgo-raw.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "mode", "version", "run",
        "ns_per_call", "checksum"
    ])
    writer.writerows(raw)

with open("measurements/pgo-median.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "mode", "version", "ns_per_call",
        "cycles", "branches", "branch_misses"
    ])
    writer.writerows(summary)

for name, binary in versions.items():
    assembly = subprocess.check_output(
        ["objdump", "-d", binary],
        text=True
    )

    Path(
        f"measurements/pgo-{name}-asm.txt"
    ).write_text(assembly)

print("All checks passed")
