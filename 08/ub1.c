#include <stdio.h>
#include <limits.h>

int f(int x)
{
    return x + 1 > x;
}

int main(void)
{
    printf("%d\n", f(INT_MAX));
    return 0;
}
