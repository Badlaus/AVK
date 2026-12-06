#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <assert.h>

#define N 1000000
#define RUNS 7
#define REPEATS 50

static uint8_t table[256];
static volatile uint64_t sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

__attribute__((noipa))
uint64_t count_compare(const unsigned char *a, size_t n)
{
    uint64_t count = 0;

    for (size_t i = 0; i < n; i++)
        count += (a[i] >= 'a' && a[i] <= 'z');

    return count;
}

__attribute__((noipa))
uint64_t count_table(const unsigned char *a, size_t n)
{
    uint64_t count = 0;

    for (size_t i = 0; i < n; i++)
        count += table[a[i]];

    return count;
}

typedef uint64_t (*count_fn)(const unsigned char *, size_t);

int main(void)
{
    unsigned char *a = malloc(N);

    if (!a)
        return 1;

    srand(12345);

    for (size_t i = 0; i < N; i++)
        a[i] = rand() % 256;

    /* Однократная инициализация таблицы */
    for (int i = 0; i < 256; i++)
        table[i] = (i >= 'a' && i <= 'z');

    uint64_t expected = count_compare(a, N);

    assert(count_table(a, N) == expected);

    count_fn functions[] = {
        count_compare, count_table
    };

    const char *names[] = {
        "compare", "table"
    };

    printf("version,run,ns_per_element,checksum\n");

    for (int r = 0; r < RUNS; r++) {
        for (int v = 0; v < 2; v++) {

            int index = (r % 2 == 0) ? v : 1 - v;

            sink = functions[index](a, N);

            double start = now();

            for (int j = 0; j < REPEATS; j++)
                sink = functions[index](a, N);

            double elapsed = now() - start;

            assert(sink == expected);

            printf("%s,%d,%.9f,%llu\n",
                   names[index],
                   r + 1,
                   elapsed * 1e9 / ((double)N * REPEATS),
                   (unsigned long long)sink);
        }
    }

    free(a);

    return 0;
}
