#include <stdio.h>
#include <immintrin.h>

long add_asm(long a, long b)
{
    __asm__("addq %1, %0"
            : "+r"(a)
            : "r"(b)
            : "cc");

    return a;
}

long add_c(long a, long b)
{
    return a + b;
}

long add_intrinsic(long a, long b)
{
    __m128i x = _mm_set_epi64x(0, a);
    __m128i y = _mm_set_epi64x(0, b);

    return _mm_cvtsi128_si64(_mm_add_epi64(x, y));
}

int main(void)
{
    long pairs[][2] = {
        {5, 7},
        {-5, 7},
        {-5, -7},
        {0, 10},
        {100, 200}
    };

    for (int i = 0; i < 5; i++) {
        long a = pairs[i][0];
        long b = pairs[i][1];

        printf("%ld + %ld: asm=%ld C=%ld intrinsic=%ld\n",
               a, b,
               add_asm(a, b),
               add_c(a, b),
               add_intrinsic(a, b));
    }

    return 0;
}
