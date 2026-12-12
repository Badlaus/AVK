#include <stdio.h>

void add(int *restrict a, const int *restrict b, const int *restrict c, int n)
{
    for (int i = 0; i < n; i++)
        a[i] = b[i] + c[i];
}

int main(void)
{
    int a[1024], b[1024], c[1024];

    for (int i = 0; i < 1024; i++) {
        b[i] = i;
        c[i] = i * 2;
    }

    add(a, b, c, 1024);

    printf("%d\n", a[1023]);
    return 0;
}
