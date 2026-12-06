int absdiff_if(int x, int y)
{
    if (x < y)
        return y - x;

    return x - y;
}

int relu_if(int x, int y)
{
    (void)y;

    if (x >= 0)
        return x;

    return 0;
}

int max_if(int x, int y)
{
    if (x > y)
        return x;

    return y;
}
