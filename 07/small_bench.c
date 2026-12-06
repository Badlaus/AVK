#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>

int absdiff_if(int, int);
int absdiff_ternary(int, int);
int absdiff_mask(int, int);

int relu_if(int, int);
int relu_ternary(int, int);
int relu_mask(int, int);

int max_if(int, int);
int max_ternary(int, int);
int max_mask(int, int);

typedef int (*operation)(int, int);

struct pair {
    int x;
    int y;
};

static volatile int64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static int64_t process(const struct pair *a,
                       size_t n, operation fn)
{
    int64_t sum = 0;

    for (size_t i = 0; i < n; i++)
        sum += fn(a[i].x, a[i].y);

    return sum;
}

int main(int argc, char **argv)
{
    if (argc != 7)
        return 1;

    operation functions[3][3] = {
        {absdiff_if, absdiff_ternary, absdiff_mask},
        {relu_if, relu_ternary, relu_mask},
        {max_if, max_ternary, max_mask}
    };

    int f = atoi(argv[1]);
    int v = atoi(argv[2]);

    if (f < 0 || f > 2 || v < 0 || v > 2)
        return 1;

    size_t n = strtoull(argv[4], NULL, 10);
    int repeats = atoi(argv[5]);
    int runs = atoi(argv[6]);

    struct pair *a = malloc(n * sizeof(*a));

    if (!a)
        return 1;

    FILE *file = fopen(argv[3], "rb");

    if (!file) {
        free(a);
        return 1;
    }

    if (fread(a, sizeof(*a), n, file) != n) {
        fclose(file);
        free(a);
        return 1;
    }

    fclose(file);

    operation fn = functions[f][v];

    /* Прогрев */
    sink = process(a, n, fn);

    for (int r = 0; r < runs; r++) {
        double start = now();

        for (int j = 0; j < repeats; j++)
            sink = process(a, n, fn);

        double elapsed = now() - start;

        printf("%d,%.9f,%lld\n",
               r + 1,
               elapsed * 1e9 / ((double)n * repeats),
               (long long)sink);
    }

    free(a);
    return 0;
}
