#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <xmmintrin.h>
#include <float.h>

#define N 2000000
#define RUNS 5

__attribute__((noipa))
static float multiply(float x, float factor)
{
    for (int i = 0; i < N; ++i)
        x *= factor;

    return x;
}

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static int compare(const void *a, const void *b)
{
    double x = *(const double *)a;
    double y = *(const double *)b;

    return (x > y) - (x < y);
}

static void bench(const char *name, float x)
{
    double times[RUNS];

    printf("%s\n", name);

    for (int i = 0; i < RUNS; ++i) {
        double start = now();

        float result = multiply(x, 0.99999988f);

        times[i] = now() - start;

        printf("run %d: %.9f s, result = %a\n",
               i + 1, times[i], (double)result);
    }

    qsort(times, RUNS, sizeof times[0], compare);

    printf("median: %.9f s\n\n", times[RUNS / 2]);
}

int main(void)
{
    unsigned original = _mm_getcsr();
    const unsigned flags = (1u << 15) | (1u << 6);

    _mm_setcsr(original & ~flags);

    printf("FLT_MIN = %e\n", FLT_MIN);

    bench("normal, FTZ/DAZ off", 1.0f);
    bench("subnormal, FTZ/DAZ off", 1e-38f);

    _mm_setcsr(original | flags);

    bench("normal, FTZ/DAZ on", 1.0f);
    bench("subnormal, FTZ/DAZ on", 1e-38f);

    _mm_setcsr(original);

    return 0;
}
