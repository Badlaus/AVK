#!/usr/bin/env python3
import os
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import NullLocator


def main():
    result_dir = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] else "measurements"
    steps = []
    ns_per_access = []

    with open(os.path.join(result_dir, "stride.csv"), "r", encoding="utf-8") as source:
        for line in source:
            fields = line.split()
            if not fields:
                continue
            steps.append(int(fields[0]))
            ns_per_access.append(float(fields[1]))

    fig, ax = plt.subplots(figsize=(8, 5))
    ax.plot(steps, ns_per_access, marker="o")

    ax.set_xscale("log", base=2)
    ax.set_xticks(steps)
    ax.set_xticklabels([str(step) for step in steps])
    ax.xaxis.set_minor_locator(NullLocator())
    ax.set_xlabel("Шаг, байт (log2)")
    ax.set_ylabel("нс/обращение")
    ax.set_title("Время доступа в зависимости от шага")
    ax.grid(True, alpha=0.3)

    fig.tight_layout()
    fig.savefig(os.path.join(result_dir, "stride.png"), dpi=150)
    plt.close(fig)


if __name__ == "__main__":
    main()
