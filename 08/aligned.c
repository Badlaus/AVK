#include <stdio.h>
#include <stdalign.h>

int *assume_aligned(void *p)
{
    return __builtin_assume_aligned(p, 32);
}

__attribute__((noinline))
int read_value(int *p)
{
    return *p;
}

int main(void)
{
    alignas(32) unsigned char buf[64] = {0};

    int *p = assume_aligned(buf + 1);

    printf("%d\n", read_value(p));

    return 0;
}
