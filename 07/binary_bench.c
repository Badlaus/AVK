#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <assert.h>

#define QUERIES 1000000

size_t lower_bound_branchy(const int *, size_t, int);
size_t lower_bound_branchless(const int *, size_t, int);
size_t lower_bound_prefetch(const int *, size_t, int);

typedef size_t (*search_fn)(const int *, size_t, int);

static volatile uint64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static uint64_t search_all(const int *a, size_t n,
                          const int *queries, search_fn fn)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < QUERIES; i++)
        sum += fn(a, n, queries[i]);

    return sum;
}

static size_t count_iterations(size_t n, int key)
{
    size_t first = 0;
    size_t len = n;
    size_t count = 0;

    while (len > 0) {
        size_t half = len / 2;
        size_t mid = first + half;

        count++;

        if (2 * mid < (size_t)key) {
            first = mid + 1;
            len -= half + 1;
        } else {
            len = half;
        }
    }

    return count;
}

int main(int argc, char **argv)
{
    if (argc != 6)
        return 1;

    size_t n = strtoull(argv[2], NULL, 10);
    int repeats = atoi(argv[4]);
    int runs = atoi(argv[5]);

    int *queries = malloc(QUERIES * sizeof(int));

    if (!queries)
        return 1;

    FILE *file = fopen(argv[3], "rb");

    if (!file) {
        free(queries);
        return 1;
    }

    if (fread(queries, sizeof(int), QUERIES, file) != QUERIES) {
        fclose(file);
        free(queries);
        return 1;
    }

    fclose(file);

    if (strcmp(argv[1], "iterations") == 0) {
        uint64_t total = 0;

        for (size_t i = 0; i < QUERIES; i++)
            total += count_iterations(n, queries[i]);

        printf("%.9f\n", (double)total / QUERIES);

        free(queries);
        return 0;
    }

    search_fn fn;

    if (strcmp(argv[1], "branchy") == 0)
        fn = lower_bound_branchy;
    else if (strcmp(argv[1], "branchless") == 0)
        fn = lower_bound_branchless;
    else if (strcmp(argv[1], "prefetch") == 0)
        fn = lower_bound_prefetch;
    else {
        free(queries);
        return 1;
    }

    int *a = malloc(n * sizeof(int));

    if (!a) {
        free(queries);
        return 1;
    }

    for (size_t i = 0; i < n; i++)
        a[i] = 2 * i;

    uint64_t expected = 0;

    for (size_t i = 0; i < QUERIES; i++) {
        size_t index = (queries[i] + 1) / 2;

        expected += index;

        if (runs > 1)
            assert(fn(a, n, queries[i]) == index);
    }

    /* Прогрев */
    sink = search_all(a, n, queries, fn);
    assert(sink == expected);

    for (int r = 0; r < runs; r++) {
        double start = now();

        for (int j = 0; j < repeats; j++)
            sink = search_all(a, n, queries, fn);

        double elapsed = now() - start;

        assert(sink == expected);

        printf("%d,%.9f,%llu\n",
               r + 1,
               elapsed * 1e9 / ((double)QUERIES * repeats),
               (unsigned long long)sink);
    }

    free(a);
    free(queries);

    return 0;
}
