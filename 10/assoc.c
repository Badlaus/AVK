#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define MAX_K 32u
#define STEP_PAGE 4096u
#define STEP_PAGE_LINE 4160u
#define READS 4000000u
#define ALIGNMENT 4096u
#define REPEATS 3

static volatile uintptr_t sink;

static double now_seconds(void)
{
    struct timespec ts;

    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

static uint8_t *follow_ring(uint8_t *node, size_t reads)
{
    for (size_t i = 0; i < reads; ++i) {
        node = *(uint8_t **)node;
    }
    return node;
}

int main(void)
{
    const size_t steps[] = {STEP_PAGE, STEP_PAGE_LINE};
    size_t needed = (size_t)(MAX_K - 1) * STEP_PAGE_LINE + sizeof(uint8_t *);
    size_t alloc_size = (needed + ALIGNMENT - 1) / ALIGNMENT * ALIGNMENT;
    uint8_t *buf = aligned_alloc(ALIGNMENT, alloc_size);

    if (buf == NULL) {
        perror("aligned_alloc");
        return EXIT_FAILURE;
    }

    for (unsigned k = 1; k <= MAX_K; ++k) {
        for (size_t si = 0; si < sizeof(steps) / sizeof(steps[0]); ++si) {
            size_t step = steps[si];

            for (unsigned i = 0; i < k; ++i) {
                unsigned next = (i + 1 == k) ? 0 : i + 1;
                uint8_t **slot = (uint8_t **)(buf + (size_t)i * step);
                *slot = buf + (size_t)next * step;
            }

            uint8_t *warm = follow_ring(buf, READS);
            sink = (uintptr_t)warm;

            double times[REPEATS];
            for (int r = 0; r < REPEATS; ++r) {
                double start = now_seconds();
                uint8_t *cur = follow_ring(buf, READS);
                double end = now_seconds();

                uint8_t *expected = buf + (size_t)(READS % k) * step;
                if (cur != expected) {
                    fprintf(stderr,
                            "assoc: ошибка проверки указателя: k=%u, step=%zu, "
                            "получено %p, ожидалось %p\n",
                            k, step, (void *)cur, (void *)expected);
                    free(buf);
                    return EXIT_FAILURE;
                }

                sink = (uintptr_t)cur;
                times[r] = end - start;
            }

            double best = times[0];
            for (int r = 1; r < REPEATS; ++r) {
                if (times[r] < best) {
                    best = times[r];
                }
            }

            double best_ns = best / (double)READS * 1e9;
            printf("%u %zu %u %.9f %.9f %.9f %.9f\n",
                   k, step, READS,
                   times[0], times[1], times[2], best_ns);
        }
    }

    free(buf);
    return 0;
}
