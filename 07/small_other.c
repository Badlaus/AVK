int absdiff_ternary(int x, int y)
{
    return x < y ? y - x : x - y;
}

int absdiff_mask(int x, int y)
{
    int d = x - y;
    int mask = -(d < 0);

    return (d ^ mask) - mask;
}

int relu_ternary(int x, int y)
{
    (void)y;
    return x >= 0 ? x : 0;
}

int relu_mask(int x, int y)
{
    (void)y;
    return x & -(x >= 0);
}

int max_ternary(int x, int y)
{
    return x > y ? x : y;
}

int max_mask(int x, int y)
{
    int mask = -(x > y);

    return (x & mask) | (y & ~mask);
}
