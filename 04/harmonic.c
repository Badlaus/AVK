#include <math.h>
#include <stdio.h>

static float pairwise(int first, int last)
{
    if (first == last)
        return 1.0f / first;

    int middle = first + (last - first) / 2;

    return pairwise(first, middle)
         + pairwise(middle + 1, last);
}

int main(void)
{
    const int n = 10000000;

    float forward = 0.0f;
    float backward = 0.0f;
    float kahan = 0.0f;
    float correction = 0.0f;
    long double reference = 0.0L;

    for (int i = 1; i <= n; ++i) {
        float term = 1.0f / i;
        forward += term;

        float adjusted = term - correction;
        float next = kahan + adjusted;
        correction = (next - kahan) - adjusted;
        kahan = next;
    }

    for (int i = n; i >= 1; --i) {
        backward += 1.0f / i;
        reference += 1.0L / i;
    }

    const float results[] = {
        forward, backward, pairwise(1, n), kahan
    };

    const char *names[] = {
        "forward", "backward", "pairwise", "kahan"
    };

    printf("reference %.17Lf\n", reference);
    printf("%-8s %-14s %s\n",
           "method", "sum", "relative_error");

    for (int i = 0; i < 4; ++i) {
        long double error =
            fabsl((long double)results[i] - reference)
            / reference;

        printf("%-8s %-14.9g %.6Le\n",
               names[i], results[i], error);
    }

    return 0;
}
