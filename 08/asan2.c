#include <stdio.h>

int main(int argc, char **argv)
{
    volatile int local[100] = {0};
    printf("%d\n", local[argc + 100]);
    return 0;
}
