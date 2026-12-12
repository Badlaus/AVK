import matplotlib.pyplot as plt
from pathlib import Path

flags = []
times = []

for line in Path("measurements/opt-times.txt").read_text().splitlines():
    name, value, unit = line.split()
    flags.append(
        "-O3 -march=native" if name == "native" else "-" + name
    )
    times.append(float(value))

plt.figure(figsize=(10, 5))
plt.bar(flags, times)

plt.xlabel("Флаги оптимизации")
plt.ylabel("Время, нс/элемент")
plt.title("Влияние оптимизации на скорость сложения массивов")

for i, value in enumerate(times):
    plt.text(i, value, f"{value:.4f}", ha="center", va="bottom")

plt.ylim(0, max(times) * 1.15)
plt.grid(axis="y", alpha=0.3)
plt.tight_layout()
plt.savefig("measurements/opt-times.png", dpi=150)
