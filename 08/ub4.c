#include <stdio.h>

int f(int *p)
{
    int x = *p;

    if (p == NULL)
        return 0;

    return x;
}

int main(void)
{
    printf("%d\n", f(NULL));
    return 0;
}
