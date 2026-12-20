"""Run from 11/. Only perf needs administrative privileges."""
from pathlib import Path
import subprocess as sp
import tempfile

events = ",".join(f"uncore_imc_free_running_{i}/data_read/" for i in (0, 1))
binary = Path(tempfile.mkdtemp(prefix="avk11-")) / "imc"
sp.run(["gcc", "-O3", "-march=native", "-fno-loop-interchange", "-Wall", "-Wextra",
        "imc.c", "-lm", "-o", binary], check=True)
for mode in ("ijk", "ikj"):
    sp.run(["taskset", "-c", "0", binary, mode], input=b"ack\nack\n", check=True)

sp.run(["sudo", "-v"], check=True)
sudo = ["sudo", "-n"]
perf = ["/usr/bin/perf", "stat", "-a", "-x", ";", "-e", events]
sp.run(sudo + perf + ["--timeout", "300"], check=True)
out = Path(tempfile.mkdtemp(dir="measurements", prefix="imc-"))
print(out, flush=True)
for rep in range(1, 4):
    for mode in ("idle", "ijk", "ikj"):
        log = out / f"{rep}-{mode}.txt"
        with log.open("x") as raw, sp.Popen(
            ["sudo", "-n", *perf, "-D", "-1", "--control", "fd:0,1", "--timeout", "1500"],
            stdin=sp.PIPE, stdout=sp.PIPE, stderr=raw
        ) as counter, sp.Popen(
            ["taskset", "-c", "0", binary, mode], stdin=sp.PIPE, stdout=sp.PIPE
        ) as bench:
            for cmd in (b"enable\n", b"disable\n"):
                if bench.stdout.readline() != cmd:
                    raise RuntimeError("benchmark synchronization failed")
                counter.stdin.write(cmd)
                counter.stdin.flush()
                if counter.stdout.readline().lstrip(b"\0") != b"ack\n":
                    raise RuntimeError(log.read_text())
                bench.stdin.write(b"ack\n")
                bench.stdin.flush()
            result = bench.stdout.readline().decode()
            if bench.wait() or counter.wait():
                raise RuntimeError(log.read_text())
            raw.write(result)
        print(log.read_text(), flush=True)
