#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

int main(int argc, char **argv) {
    char *end;
    long size = argc == 2 ? strtol(argv[1], &end, 10) : 0;
    if (size < 4096 || size > (1L << 30) || *end) {
        fprintf(stderr, "Usage: %s BYTES (4096..1073741824)\n", argv[0]);
        return 1;
    }
    size_t bytes = (size_t)size;

    uint8_t *a = malloc(bytes);
    if (!a) return 1;

    for (size_t i = 0; i < bytes; i++)
        a[i] = (uint8_t)i;

    volatile uint64_t sink = 0;
    double best_r = 1e30, best_w = 1e30;

    for (int r = 0; r < 5; r++) {
        uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;

        __asm__ volatile("" ::: "memory");
        double t0 = now();

        size_t i = 0;
        for (; i + 3 < bytes; i += 4) {
            s0 += a[i];
            s1 += a[i+1];
            s2 += a[i+2];
            s3 += a[i+3];
        }
        for (; i < bytes; i++)
            s0 += a[i];

        double t = now() - t0;
        if (t < best_r) best_r = t;
        sink ^= s0 ^ s1 ^ s2 ^ s3;
    }

    for (int r = 0; r < 5; r++) {
        double t0 = now();

        for (size_t i = 0; i < bytes; i++)
            a[i] = (uint8_t)i;

        __asm__ volatile("" ::: "memory");

        double t = now() - t0;
        if (t < best_w) best_w = t;
        sink ^= a[0];
    }

    (void)sink;
    printf("%zu %.2f %.2f\n", bytes,
           bytes / best_r / 1e9,
           bytes / best_w / 1e9);

    free(a);
    return 0;
}
