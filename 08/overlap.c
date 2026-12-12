#include <stdio.h>

void scale(int *dst, const int *src, int n)
{
    for (int i = 0; i < n; i++)
        dst[i] = src[i] * 2;
}

void scale_r(int *restrict dst,
             const int *restrict src, int n)
{
    for (int i = 0; i < n; i++)
        dst[i] = src[i] * 2;
}

int main(void)
{
    int a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
    int b[8] = {1, 2, 3, 4, 5, 6, 7, 8};

    scale(a + 1, a, 7);
    scale_r(b + 1, b, 7);

    printf("Without restrict: ");
    for (int i = 0; i < 8; i++)
        printf("%d ", a[i]);

    printf("\nWith restrict:    ");
    for (int i = 0; i < 8; i++)
        printf("%d ", b[i]);

    printf("\n");
    return 0;
}
