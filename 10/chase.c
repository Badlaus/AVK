#define _GNU_SOURCE
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>

#define NODE_BYTES 64u
#define N_NODES ((uint32_t)1u << 24)
#define ALIGN_BYTES ((size_t)2u * 1024u * 1024u)
#define BUFFER_BYTES ((size_t)N_NODES * NODE_BYTES)
#define CHECKPOINTS 32u
#define REPEATS 3
#define SEED UINT64_C(0x9e3779b97f4a7c15)

static volatile uint32_t sink;
static uint64_t rng_state = SEED;

static double now_seconds(void)
{
    struct timespec ts;

    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

static uint64_t random_u64(void)
{
    uint64_t z = (rng_state += UINT64_C(0x9e3779b97f4a7c15));

    z = (z ^ (z >> 30)) * UINT64_C(0xbf58476d1ce4e5b9);
    z = (z ^ (z >> 27)) * UINT64_C(0x94d049bb133111eb);
    return z ^ (z >> 31);
}

static uint32_t *build_sattolo(uint32_t n)
{
    uint32_t *next = malloc((size_t)n * sizeof(*next));

    if (next == NULL) {
        perror("malloc");
        exit(EXIT_FAILURE);
    }

    for (uint32_t i = 0; i < n; ++i) {
        next[i] = i;
    }

    for (uint32_t i = n - 1; i > 0; --i) {
        uint32_t j = (uint32_t)(random_u64() % i);
        uint32_t tmp = next[i];
        next[i] = next[j];
        next[j] = tmp;
    }

    return next;
}

static void node_set_next(uint8_t *base, uint32_t idx, uint32_t next)
{
    memcpy(base + (size_t)idx * NODE_BYTES, &next, sizeof(next));
}

static uint32_t node_get_next(const uint8_t *base, uint32_t idx)
{
    uint32_t next = 0;

    memcpy(&next, base + (size_t)idx * NODE_BYTES, sizeof(next));
    return next;
}

static void report_vma_anonhugepages(const char *mode, const uint8_t *base)
{
    FILE *fp = fopen("/proc/self/smaps", "r");
    char line[512];
    const unsigned long long target = (unsigned long long)(uintptr_t)base;
    int in_target = 0;
    int found_vma = 0;
    int found_anon = 0;

    if (fp == NULL) {
        perror("/proc/self/smaps");
        exit(EXIT_FAILURE);
    }

    while (fgets(line, sizeof(line), fp) != NULL) {
        unsigned long long start = 0;
        unsigned long long end = 0;

        if (sscanf(line, "%llx-%llx", &start, &end) == 2) {
            if (in_target) {
                break;
            }
            in_target = (start <= target && target < end);
            if (in_target) {
                found_vma = 1;
                fprintf(stderr, "mode=%s array VMA 0x%llx-0x%llx\n",
                        mode, start, end);
            }
            continue;
        }

        if (in_target &&
            strncmp(line, "AnonHugePages:",
                    sizeof("AnonHugePages:") - 1) == 0) {
            fprintf(stderr, "mode=%s smaps %s", mode, line);
            found_anon = 1;
            break;
        }
    }

    fclose(fp);

    if (!found_vma) {
        fprintf(stderr, "mode=%s array VMA not found in smaps\n", mode);
    } else if (!found_anon) {
        fprintf(stderr, "mode=%s smaps AnonHugePages not reported\n", mode);
    }
}

static void report_meminfo_anonhugepages(const char *mode)
{
    FILE *fp = fopen("/proc/meminfo", "r");
    char line[512];
    int found = 0;

    if (fp == NULL) {
        perror("/proc/meminfo");
        exit(EXIT_FAILURE);
    }

    while (fgets(line, sizeof(line), fp) != NULL) {
        if (strncmp(line, "AnonHugePages:",
                    sizeof("AnonHugePages:") - 1) == 0) {
            fprintf(stderr, "mode=%s meminfo %s", mode, line);
            found = 1;
            break;
        }
    }

    fclose(fp);

    if (!found) {
        fprintf(stderr, "mode=%s meminfo AnonHugePages not reported\n", mode);
    }
}

static void warmup_and_collect(const uint8_t *base,
                               uint32_t checkpoints[CHECKPOINTS])
{
    const size_t block = (size_t)N_NODES / CHECKPOINTS;
    uint32_t pos = 0;

    for (size_t c = 0; c < CHECKPOINTS; ++c) {
        checkpoints[c] = pos;
        for (size_t step = 0; step < block; ++step) {
            pos = node_get_next(base, pos);
        }
    }

    if (pos != checkpoints[0]) {
        fprintf(stderr, "warmup did not close the chain: %u != %u\n",
                pos, checkpoints[0]);
        exit(EXIT_FAILURE);
    }

    sink = pos;
}

static void run_mode(const char *mode, int advice, const char *advice_name,
                     const uint32_t *links,
                     const unsigned *m_values, size_t m_count)
{
    uint8_t *base = aligned_alloc(ALIGN_BYTES, BUFFER_BYTES);
    uint32_t checkpoints[CHECKPOINTS];

    if (base == NULL) {
        perror("aligned_alloc");
        exit(EXIT_FAILURE);
    }

    if (madvise(base, BUFFER_BYTES, advice) != 0) {
        fprintf(stderr, "mode=%s madvise(%s) failed: %s\n",
                mode, advice_name, strerror(errno));
        free(base);
        exit(EXIT_FAILURE);
    }
    fprintf(stderr, "mode=%s madvise(%s)=ok\n", mode, advice_name);

    for (uint32_t i = 0; i < N_NODES; ++i) {
        node_set_next(base, i, links[i]);
    }

    report_vma_anonhugepages(mode, base);
    report_meminfo_anonhugepages(mode);

    warmup_and_collect(base, checkpoints);

    for (size_t v = 0; v < m_count; ++v) {
        unsigned m = m_values[v];
        unsigned spacing = CHECKPOINTS / m;
        const size_t steps = (size_t)N_NODES / m;
        uint32_t starts[CHECKPOINTS];
        uint32_t expected[CHECKPOINTS];
        double times[REPEATS];

        for (unsigned j = 0; j < m; ++j) {
            starts[j] = checkpoints[j * spacing];
            expected[j] = checkpoints[((j + 1) * spacing) % CHECKPOINTS];
        }

        for (int r = 0; r < REPEATS; ++r) {
            uint32_t indices[CHECKPOINTS];

            for (unsigned j = 0; j < m; ++j) {
                indices[j] = starts[j];
            }

            double start = now_seconds();
            for (size_t step = 0; step < steps; ++step) {
                for (unsigned j = 0; j < m; ++j) {
                    indices[j] = node_get_next(base, indices[j]);
                }
            }
            double end = now_seconds();

            for (unsigned j = 0; j < m; ++j) {
                if (indices[j] != expected[j]) {
                    fprintf(stderr,
                            "mode=%s m=%u repeat=%d chain=%u final=%u expected=%u\n",
                            mode, m, r + 1, j, indices[j], expected[j]);
                    free(base);
                    exit(EXIT_FAILURE);
                }
                sink ^= indices[j];
            }

            times[r] = end - start;
        }

        double best = times[0];
        for (int r = 1; r < REPEATS; ++r) {
            if (times[r] < best) {
                best = times[r];
            }
        }

        double ns_per_access = best / (double)N_NODES * 1e9;
        double gb_per_s = (double)BUFFER_BYTES / best / 1e9;

        printf("%s %u %u %.9f %.9f %.9f %.9f %.9f\n",
               mode, m, (unsigned)N_NODES,
               times[0], times[1], times[2],
               ns_per_access, gb_per_s);
    }

    free(base);
}

int main(void)
{
    const unsigned normal_m[] = {1, 2, 4, 8, 16, 32};
    const unsigned huge_m[] = {1};
    uint32_t *links = build_sattolo(N_NODES);

    run_mode("normal", MADV_NOHUGEPAGE, "MADV_NOHUGEPAGE", links,
             normal_m, sizeof(normal_m) / sizeof(normal_m[0]));
    run_mode("huge", MADV_HUGEPAGE, "MADV_HUGEPAGE", links,
             huge_m, sizeof(huge_m) / sizeof(huge_m[0]));

    free(links);
    return 0;
}
