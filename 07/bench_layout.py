import csv
import statistics
import subprocess

rows = []

for r in range(7):
    alignments = [16, 32]

    if r % 2:
        alignments.reverse()

    for alignment in alignments:
        output = subprocess.check_output(
            [
                "taskset", "-c", "2",
                f"./dispatch_align{alignment}",
                "indirect", "random", "4", "1"
            ],
            text=True
        )

        _, ns, checksum = output.strip().split(",")

        rows.append([alignment, r + 1, float(ns), checksum])

with open("measurements/dispatch-layout.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow([
        "alignment", "run", "ns_per_call", "checksum"
    ])
    writer.writerows(rows)

for alignment in [16, 32]:
    times = [r[2] for r in rows if r[0] == alignment]

    print(alignment, statistics.median(times), "ns/call")
