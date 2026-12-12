#include <cstdio>
#include <cstdlib>

int half_plain(int x)
{
    return x / 2;
}

int half(int x)
{
    [[assume(x >= 0)]];
    return x / 2;
}

int main(int argc, char **argv)
{
    int x = argc > 1 ? std::atoi(argv[1]) : 10;

    std::printf("Without assume: %d\n", half_plain(x));
    std::printf("With assume: %d\n", half(x));

    return 0;
}
