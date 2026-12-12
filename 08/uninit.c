#include <stdio.h>

int main(int argc, char **argv)
{
    volatile int a[2];

    if (a[argc != 1])
        puts("True");
    else
        puts("False");

    return 0;
}
