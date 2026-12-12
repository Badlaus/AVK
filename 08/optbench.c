
#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>

#define N 1000000
#define RUNS 5

static int32_t a[N], b[N], c[N];
static volatile int32_t sink;

__attribute__((noinline))
void add_arrays(int32_t *x,
                const int32_t *y,
                const int32_t *z,
                size_t n)
{
    for (size_t i = 0; i < n; i++)
        x[i] = y[i] + z[i];
}

double now_ns(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1e9 + t.tv_nsec;
}

int compare(const void *a, const void *b)
{
    double x = *(const double *)a;
    double y = *(const double *)b;
    return (x > y) - (x < y);
}

int main(void)
{
    double times[RUNS];

    for (size_t i = 0; i < N; i++) {
        b[i] = i;
        c[i] = i * 2;
    }

    for (int r = 0; r < RUNS; r++) {
        double start = now_ns();

        add_arrays(a, b, c, N);

        double end = now_ns();

        sink = a[N - 1];
        times[r] = (end - start) / N;
    }

    qsort(times, RUNS, sizeof(double), compare);

    printf("%.6f ns/element\n", times[RUNS / 2]);

    return 0;
}
