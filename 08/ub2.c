#include <stdio.h>

int g(int x)
{
    return x << 8;
}

int main(void)
{
    printf("%d\n", g(-1));
    return 0;
}
