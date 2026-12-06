#include <assert.h>
#include <stddef.h>
#include <stdio.h>

void cond_if(int a, int *p)
{
    if (p && a > 0)
        *p += a;
}

void cond_goto(int a, int *p)
{
    if (p == NULL)
        goto done;

    if (a <= 0)
        goto done;

    *p += a;

done:
    return;
}

void cond_branchless(int a, int *p)
{
    if (p != NULL)
        *p += (a > 0) * a;
}

typedef void (*cond_fn)(int, int *);

int main(void)
{
    cond_fn functions[] = {
        cond_if, cond_goto, cond_branchless
    };

    for (int i = 0; i < 3; i++) {
        int x = 10;

        functions[i](5, &x);
        assert(x == 15);

        functions[i](0, &x);
        assert(x == 15);

        functions[i](-5, &x);
        assert(x == 15);

        functions[i](5, NULL);
        functions[i](0, NULL);
        functions[i](-5, NULL);
    }

    puts("OK");

    return 0;
}	
