#include <stddef.h>

size_t lower_bound_branchless(const int *a, size_t n, int key)
{
    size_t first = 0;
    size_t len = n;

    while (len > 0) {
        size_t half = len / 2;
        size_t mid = first + half;
        size_t right = len - half - 1;

        size_t mask = 0 - (size_t)(a[mid] < key);

        first += (half + 1) & mask;
        len = (half & ~mask) | (right & mask);
    }

    return first;
}

size_t lower_bound_prefetch(const int *a, size_t n, int key)
{
    size_t first = 0;
    size_t len = n;

    while (len > 0) {
        size_t half = len / 2;
        size_t mid = first + half;
        size_t right = len - half - 1;

        size_t left_next = first + half / 2;
        size_t right_next =
            mid + (right != 0) + right / 2;

        __builtin_prefetch(a + left_next, 0, 1);
        __builtin_prefetch(a + right_next, 0, 1);

        size_t mask = 0 - (size_t)(a[mid] < key);

        first += (half + 1) & mask;
        len = (half & ~mask) | (right & mask);
    }

    return first;
}
