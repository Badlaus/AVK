#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <assert.h>

#define N 1000000

uint64_t dispatch_switch(unsigned, uint64_t);
uint64_t dispatch_indirect(unsigned, uint64_t);
uint64_t dispatch_direct(unsigned, uint64_t);

typedef uint64_t (*dispatch_fn)(unsigned, uint64_t);

static volatile uint64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

__attribute__((noipa))
static uint64_t process(const unsigned *ids, dispatch_fn fn)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < N; i++)
        sum += fn(ids[i], i);

    return sum;
}

int main(int argc, char **argv)
{
    if (argc != 5)
        return 1;

    dispatch_fn fn;

    if (strcmp(argv[1], "switch") == 0)
        fn = dispatch_switch;
    else if (strcmp(argv[1], "indirect") == 0)
        fn = dispatch_indirect;
    else if (strcmp(argv[1], "direct") == 0)
        fn = dispatch_direct;
    else
        return 1;

    int repeats = atoi(argv[3]);
    int runs = atoi(argv[4]);

    unsigned *ids = malloc(N * sizeof(*ids));

    if (!ids)
        return 1;

    srand(12345);

    uint64_t expected = 0;

    for (size_t i = 0; i < N; i++) {
        if (strcmp(argv[2], "constant") == 0)
            ids[i] = 0;
        else if (strcmp(argv[2], "cyclic") == 0)
            ids[i] = i % 8;
        else
            ids[i] = rand() % 8;

        expected += i + 2;

        if (fn != dispatch_direct)
            expected += ids[i];
    }

    sink = process(ids, fn);
    assert(sink == expected);

    for (int r = 0; r < runs; r++) {
        double start = now();

        for (int j = 0; j < repeats; j++)
            sink = process(ids, fn);

        double elapsed = now() - start;

        assert(sink == expected);

        printf("%d,%.9f,%llu\n",
               r + 1,
               elapsed * 1e9 / ((double)N * repeats),
               (unsigned long long)sink);
    }

    free(ids);

    return 0;
}
