#include <stdio.h>

__attribute__((noipa))
float calculate(float a, float b, float c)
{
    return a * b + c;
}

int main(void)
{
    float a = 1.0f + 0x1p-23f;
    float b = 1.0f - 0x1p-23f;
    float c = -1.0f;

    float result = calculate(a, b, c);

    printf("a = %.15g\n", a);
    printf("b = %.15g\n", b);
    printf("c = %.15g\n", c);
    printf("result = %.15g\n", result);

    return 0;
}
