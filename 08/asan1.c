#include <stdlib.h>

int main(void)
{
    char *p = malloc(16);
    p[24] = 42;
    free(p);
    return 0;
}
