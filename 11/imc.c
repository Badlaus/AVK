/* Reuse the exact input, multiplication loops and validation from module 11. */
#define main benchmark_main
#include "cache_friendly.c"
#undef main
#include <unistd.h>

static void control(const char *command)
{
    char reply[32];
    puts(command);
    fflush(stdout);
    if (!fgets(reply, sizeof reply, stdin) || strcmp(reply, "ack\n"))
        exit(2);
}

int main(int argc, char **argv)
{
    if (argc != 2)
        return 2;
    int idle = !strcmp(argv[1], "idle");
    int ikj = !strcmp(argv[1], "ikj");
    if (!idle && !ikj && strcmp(argv[1], "ijk"))
        return 2;
    init_matrices();
    control("enable");
    uint64_t start = now_ns();
    if (idle)
        usleep(200000);
    else if (ikj)
        matmul_ikj();
    else
        matmul_ijk();
    uint64_t elapsed = now_ns() - start;
    control("disable");
    int64_t sum = 0;
    if (!idle && (!validate_full_matmul(&sum) || sum != 42))
        return 1;
    printf("%s,%" PRIu64 ",%" PRId64 "\n", argv[1], elapsed, sum);
    return 0;
}
