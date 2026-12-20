#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define BYTES (256u * 1024u * 1024u)
#define REPEATS 3

static volatile uint64_t sink;

static double now_seconds(void)
{
    struct timespec ts;

    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

int main(void)
{
    uint8_t *a = malloc(BYTES);

    if (a == NULL) {
        perror("malloc");
        return EXIT_FAILURE;
    }

    for (size_t i = 0; i < BYTES; ++i) {
        a[i] = (uint8_t)i;
    }

    for (size_t step = 1; step <= 4096; step <<= 1) {
        uint64_t expected_sum = 0;

        if (step < 256) {
            for (size_t offset = 0; offset < 256; offset += step) {
                expected_sum += (uint64_t)(uint8_t)offset;
            }
            expected_sum *= BYTES / 256;
        }

        double times[REPEATS];

        for (int r = 0; r < REPEATS; ++r) {
            uint64_t sum = 0;
            double start = now_seconds();

            for (size_t i = 0; i < BYTES; i += step) {
                sum += a[i];
            }

            double end = now_seconds();

            if (sum != expected_sum) {
                fprintf(stderr,
                        "stride: ошибка проверки суммы: step=%zu, повтор=%d, "
                        "получено %llu, ожидалось %llu\n",
                        step, r,
                        (unsigned long long)sum,
                        (unsigned long long)expected_sum);
                free(a);
                return EXIT_FAILURE;
            }

            sink = sum;
            times[r] = end - start;
        }

        double best = times[0];
        for (int r = 1; r < REPEATS; ++r) {
            if (times[r] < best) {
                best = times[r];
            }
        }

        size_t accesses = BYTES / step;
        double ns_per_access = best / (double)accesses * 1e9;
        double gb_per_s = (double)BYTES / best / 1e9;

        printf("%zu %.9f %.9f %.9f %.9f %.9f\n",
               step, ns_per_access, gb_per_s,
               times[0], times[1], times[2]);
    }

    free(a);
    return 0;
}
