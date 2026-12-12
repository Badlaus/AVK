#include <stdlib.h>

int main(void)
{
    void *volatile p = malloc(10);
    return 0;
}
