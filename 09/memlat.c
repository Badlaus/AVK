#include <inttypes.h>
#include <linux/perf_event.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

static uint64_t rng_state = 88172645463325252ull;

static uint64_t rng(void) {
    rng_state ^= rng_state << 13;
    rng_state ^= rng_state >> 7;
    rng_state ^= rng_state << 17;
    return rng_state;
}

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static uint64_t cycles(int fd) {
    uint64_t value;
    if (read(fd, &value, sizeof value) != sizeof value) {
        fprintf(stderr, "Cannot read CPU cycles\n");
        exit(1);
    }
    return value;
}

static size_t walk(const size_t *p, size_t steps) {
    size_t i = 0;
    for (size_t k = 0; k < steps; k++)
        i = p[i];
    return i;
}

int main(int argc, char **argv) {
    char *end;
    long size = argc == 2 ? strtol(argv[1], &end, 10) : 0;
    if (size < 4096 || size > (1L << 30) || *end || size % sizeof(size_t)) {
        fprintf(stderr, "Usage: %s BYTES (4096..1073741824, multiple of %zu)\n",
                argv[0], sizeof(size_t));
        return 1;
    }
    size_t bytes = (size_t)size;
    size_t n = bytes / sizeof(size_t);
    size_t *p = malloc(bytes);
    if (!p) return 1;

    struct perf_event_attr attr = {
        .type = PERF_TYPE_HARDWARE,
        .size = sizeof attr,
        .config = PERF_COUNT_HW_CPU_CYCLES,
        .exclude_kernel = 1,
        .exclude_hv = 1
    };
    int fd = syscall(SYS_perf_event_open, &attr, 0, -1, -1, 0);
    if (fd < 0) {
        perror("perf_event_open");
        free(p);
        return 1;
    }

    for (size_t i = 0; i < n; i++)
        p[i] = i;

    for (size_t i = n - 1; i > 0; i--) {
        size_t j = rng() % i;
        size_t t = p[i];
        p[i] = p[j];
        p[j] = t;
    }

    volatile size_t sink = walk(p, n);
    size_t steps = 1000000;
    double start = now();
    sink ^= walk(p, steps);
    double elapsed = now() - start;

    // После пробного прохода подбираем общее число шагов для трёх повторов.
    double t[3];
    uint64_t ticks[3];
    int r = 0;
    for (int attempt = 0; attempt < 5 && elapsed > 0; attempt++) {
        steps = (size_t)(steps * 0.35 / elapsed) + 1;
        for (r = 0; r < 3; r++) {
            uint64_t before = cycles(fd);
            start = now();
            size_t i = walk(p, steps);
            t[r] = now() - start;
            ticks[r] = cycles(fd) - before;
            sink ^= i;
            if (t[r] < 0.2 || t[r] > 1.0) {
                elapsed = t[r];
                break;
            }
        }
        if (r == 3) break;
    }
    (void)sink;
    close(fd);
    free(p);

    if (r != 3 || !ticks[0] || !ticks[1] || !ticks[2]) {
        fprintf(stderr, "Invalid measurement duration or CPU cycle count\n");
        return 1;
    }

    int best = t[0] < t[1] ? 0 : 1;
    if (t[2] < t[best]) best = 2;
    printf("%zu %zu %.9f %.9f %.9f %" PRIu64 " %" PRIu64 " %" PRIu64 " %.3f %.3f\n",
           bytes, steps, t[0], t[1], t[2], ticks[0], ticks[1], ticks[2],
           t[best] * 1e9 / steps, (double)ticks[best] / steps);
    return 0;
}
