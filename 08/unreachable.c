#include <stdio.h>
#include <stdlib.h>

int select_value(int x)
{
    switch (x) {
        case 0:
            return 10;
        case 1:
            return 20;
        case 2:
            return 30;
        default:
            __builtin_unreachable();
    }
}

int main(int argc, char **argv)
{
    int x = argc > 1 ? atoi(argv[1]) : 0;

    printf("%d\n", select_value(x));

    return 0;
}
