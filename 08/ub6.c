#include <stdio.h>

int foo(int *x, short *y)
{
    *x = 5;
    *y = 10;
    return *x;
}

int main(void)
{
    int i = 0;

    printf("%d\n", foo(&i, (short *)&i));
    return 0;
}
