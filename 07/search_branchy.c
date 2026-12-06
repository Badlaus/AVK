#include <stddef.h>

size_t lower_bound_branchy(const int *a, size_t n, int key)
{
    size_t first = 0;
    size_t len = n;

    while (len > 0) {
        size_t half = len / 2;
        size_t mid = first + half;

        if (a[mid] < key) {
            first = mid + 1;
            len -= half + 1;
        } else {
            len = half;
        }
    }

    return first;
}
