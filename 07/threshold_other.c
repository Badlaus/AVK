#include <stddef.h>
#include <stdint.h>

uint64_t sum_ternary(const int *a, size_t n, int p)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++)
        sum += (a[i] < p) ? a[i] : 0;

    return sum;
}

uint64_t sum_mul(const int *a, size_t n, int p)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++)
        sum += a[i] * (a[i] < p);

    return sum;
}

uint64_t sum_all(const int *a, size_t n, int p)
{
    (void)p;

    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++)
        sum += a[i];

    return sum;
}
