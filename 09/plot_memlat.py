from math import log2

import matplotlib.pyplot as plt

with open("measurements/current/memlat.csv") as data:
    rows = sorted((int(row[0]), float(row[8])) for row in map(str.split, data))
es = [log2(size) for size, _ in rows]
ns = [latency for _, latency in rows]

plt.figure(figsize=(11, 5))
plt.plot(es, ns, "o-")
plt.xlabel("Размер массива, 2^N байт")
plt.ylabel("Латентность, нс")
plt.xticks(range(12, 31))
plt.grid(True)
plt.tight_layout()
plt.savefig("measurements/current/memory-latency.png", dpi=150)
