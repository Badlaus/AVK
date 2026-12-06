#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <assert.h>

#define N 1000000
#define RUNS 7
#define REPEATS 10

struct order {
    int buy;
    int amount;
};

struct totals {
    uint64_t buy;
    uint64_t sell;
};

static volatile struct totals sink;

static double now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);

    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

__attribute__((noipa))
struct totals process_branchy(const struct order *a,
                             size_t n,
                             int *buys,
                             int *sells)
{
    (void)buys;
    (void)sells;

    struct totals result = {0, 0};

    for (size_t i = 0; i < n; i++) {
        if (a[i].buy)
            result.buy += a[i].amount;
        else
            result.sell += a[i].amount;
    }

    return result;
}

__attribute__((noipa))
struct totals process_split(const struct order *a,
                            size_t n,
                            int *buys,
                            int *sells)
{
    size_t nb = 0;
    size_t ns = 0;

    /* Разделение заказов */
    for (size_t i = 0; i < n; i++) {
        if (a[i].buy)
            buys[nb++] = a[i].amount;
        else
            sells[ns++] = a[i].amount;
    }

    struct totals result = {0, 0};

    /* Однородная обработка */
    for (size_t i = 0; i < nb; i++)
        result.buy += buys[i];

    for (size_t i = 0; i < ns; i++)
        result.sell += sells[i];

    return result;
}

typedef struct totals (*process_fn)(
    const struct order *, size_t, int *, int *
);

int main(void)
{
    struct order *a = malloc(N * sizeof(*a));
    int *buys = malloc(N * sizeof(*buys));
    int *sells = malloc(N * sizeof(*sells));

    if (!a || !buys || !sells) {
        free(a);
        free(buys);
        free(sells);
        return 1;
    }

    srand(12345);

    for (size_t i = 0; i < N; i++) {
        a[i].buy = rand() % 2;
        a[i].amount = 1 + rand() % 1000;
    }

    struct totals expected =
        process_branchy(a, N, buys, sells);

    process_fn functions[] = {
        process_branchy, process_split
    };

    const char *names[] = {
        "branchy", "split"
    };

    printf("version,run,ns_per_order,buy_total,sell_total\n");

    for (int r = 0; r < RUNS; r++) {
        for (int v = 0; v < 2; v++) {

            int index = r % 2 == 0 ? v : 1 - v;

            sink = functions[index](a, N, buys, sells);

            double start = now();

            for (int j = 0; j < REPEATS; j++)
                sink = functions[index](a, N, buys, sells);

            double elapsed = now() - start;

            assert(sink.buy == expected.buy);
            assert(sink.sell == expected.sell);

            printf("%s,%d,%.9f,%llu,%llu\n",
                   names[index],
                   r + 1,
                   elapsed * 1e9 / ((double)N * REPEATS),
                   (unsigned long long)sink.buy,
                   (unsigned long long)sink.sell);
        }
    }

    free(a);
    free(buys);
    free(sells);

    return 0;
}
