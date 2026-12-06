#include <stddef.h>
#include <stdint.h>

uint64_t sum_if(const int *a, size_t n, int p)
{
    uint64_t sum = 0;

    for (size_t i = 0; i < n; i++) {
        if (a[i] < p)
            sum += a[i];
    }

    return sum;
}
