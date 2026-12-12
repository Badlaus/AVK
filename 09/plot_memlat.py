import matplotlib.pyplot as plt

rows = [line.split() for line in open("measurements/memlat.csv")]
es = [int(r[0]) for r in rows]
ns = [float(r[1]) for r in rows]

plt.figure(figsize=(11, 5))
plt.plot(es, ns, "o-")
plt.xlabel("Размер массива, 2^N байт")
plt.ylabel("Латентность, нс")
plt.xticks(es)
plt.grid(True)
plt.tight_layout()
plt.savefig("measurements/memory-latency.png", dpi=150)
