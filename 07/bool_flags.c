#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <assert.h>

#define N 1000000
#define RUNS 7
#define REPEATS 50

static volatile uint64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

__attribute__((noipa))
uint64_t inc_if(const int *values, const int *flags, size_t n)
{
    (void)values;

    uint64_t count = 0;

    for (size_t i = 0; i < n; i++) {
        if (flags[i])
            count++;
    }

    return count;
}

__attribute__((noipa))
uint64_t inc_arithmetic(const int *values, const int *flags, size_t n)
{
    (void)values;

    uint64_t count = 0;

    for (size_t i = 0; i < n; i++)
        count += flags[i];

    return count;
}

__attribute__((noipa))
uint64_t zero_if(const int *values, const int *flags, size_t n)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++) {
        int x = values[i];

        if (flags[i])
            x = 0;

        sum += x;
    }

    return sum;
}

__attribute__((noipa))
uint64_t zero_arithmetic(const int *values, const int *flags, size_t n)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++)
        sum += values[i] * (1 - flags[i]);

    return sum;
}

typedef uint64_t (*bench_fn)(const int *, const int *, size_t);

int main(void)
{
    int *values = malloc(N * sizeof(*values));
    int *flags = malloc(N * sizeof(*flags));

    if (!values || !flags) {
        free(values);
        free(flags);
        return 1;
    }

    srand(12345);

    for (size_t i = 0; i < N; i++) {
        values[i] = rand() % 1000;
        flags[i] = rand() % 2;
    }

    bench_fn functions[] = {
        inc_if, inc_arithmetic,
        zero_if, zero_arithmetic
    };

    const char *names[] = {
        "inc_if", "inc_arithmetic",
        "zero_if", "zero_arithmetic"
    };

    uint64_t expected[] = {
        inc_if(values, flags, N),
        zero_if(values, flags, N)
    };

    assert(inc_arithmetic(values, flags, N) == expected[0]);
    assert(zero_arithmetic(values, flags, N) == expected[1]);

    printf("version,run,ns_per_element,checksum\n");

    for (int r = 0; r < RUNS; r++) {
        for (int v = 0; v < 4; v++) {
            int index = r % 2 == 0 ? v : 3 - v;

            sink = functions[index](values, flags, N);

            double start = now();

            for (int j = 0; j < REPEATS; j++)
                sink = functions[index](values, flags, N);

            double elapsed = now() - start;

            assert(sink == expected[index / 2]);

            printf("%s,%d,%.9f,%llu\n",
                   names[index], r + 1,
                   elapsed * 1e9 / ((double)N * REPEATS),
                   (unsigned long long)sink);
        }
    }

    free(values);
    free(flags);

    return 0;
}
