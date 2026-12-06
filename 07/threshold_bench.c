#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

uint64_t sum_if(const int *, size_t, int);
uint64_t sum_ternary(const int *, size_t, int);
uint64_t sum_mul(const int *, size_t, int);
uint64_t sum_all(const int *, size_t, int);

typedef uint64_t (*sum_fn)(const int *, size_t, int);

static volatile uint64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

int main(int argc, char **argv)
{
    if (argc != 7)
        return 1;

    sum_fn fn;

    if (strcmp(argv[1], "if") == 0)
        fn = sum_if;
    else if (strcmp(argv[1], "ternary") == 0)
        fn = sum_ternary;
    else if (strcmp(argv[1], "mul") == 0)
        fn = sum_mul;
    else if (strcmp(argv[1], "all") == 0)
        fn = sum_all;
    else
        return 1;

    size_t n = strtoull(argv[3], NULL, 10);
    int p = atoi(argv[4]);
    int repeats = atoi(argv[5]);
    int runs = atoi(argv[6]);

    int *a = malloc(n * sizeof(int));

    if (!a)
        return 1;

    FILE *f = fopen(argv[2], "rb");

    if (!f) {
        free(a);
        return 1;
    }

    if (fread(a, sizeof(int), n, f) != n) {
        fclose(f);
        free(a);
        return 1;
    }

    fclose(f);

    /* Прогрев */
    sink = fn(a, n, p);

    /* Измерения */
    for (int r = 0; r < runs; r++) {
        double start = now();

        for (int j = 0; j < repeats; j++)
            sink = fn(a, n, p);

        double elapsed = now() - start;

        printf("%d,%.9f,%llu\n",
               r + 1,
               elapsed * 1e9 / ((double)n * repeats),
               (unsigned long long)sink);
    }

    free(a);
    return 0;
}
