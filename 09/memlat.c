#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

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

int main(int argc, char **argv) {
    int e = argc > 1 ? atoi(argv[1]) : 20;
    size_t bytes = argc > 3 ? strtoull(argv[3], NULL, 10) : (size_t)1 << e;
    size_t n = bytes / sizeof(size_t);
    size_t *p = malloc(n * sizeof *p);

    if (!p) return 1;

    for (size_t i = 0; i < n; i++)
        p[i] = i;

    for (size_t i = n - 1; i > 0; i--) {
        size_t j = rng() % i;
        size_t t = p[i];
        p[i] = p[j];
        p[j] = t;
    }

    volatile size_t sink = 0;
    size_t i = 0;

    for (size_t k = 0; k < n; k++)
        i = p[i];

    sink ^= i;

    long steps = argc > 2 ? atol(argv[2]) : 1000000;
    double t[3];

    for (int r = 0; r < 3; r++) {
        i = 0;
        double t0 = now();

        for (long k = 0; k < steps; k++)
            i = p[i];

        t[r] = now() - t0;
        sink ^= i;
    }

    double best = t[0] < t[1] ? t[0] : t[1];

    if (t[2] < best)
        best = t[2];

    printf("%d %.3f\n", e, best * 1e9 / steps);

    free(p);
    return 0;
}
