#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdint.h>
#include <time.h>
#include <x86intrin.h>

#define N 1000000
#define SIZE 1024

static unsigned next[SIZE];
static volatile unsigned sink;

static inline uint64_t read_tsc(void)
{
    uint32_t lo, hi;

    __asm__ volatile("rdtsc"
                     : "=a"(lo), "=d"(hi));

    return ((uint64_t)hi << 32) | lo;
}

static inline uint64_t start_tsc(void)
{
    uint32_t lo, hi;

    __asm__ volatile("lfence\n\t"
                     "rdtsc\n\t"
                     "lfence"
                     : "=a"(lo), "=d"(hi)
                     :
                     : "memory");

    return ((uint64_t)hi << 32) | lo;
}

static inline uint64_t stop_tsc(void)
{
    uint32_t lo, hi;

    __asm__ volatile("rdtscp\n\t"
                     "lfence"
                     : "=a"(lo), "=d"(hi)
                     :
                     : "rcx", "memory");

    return ((uint64_t)hi << 32) | lo;
}

static double now_ns(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);

    return t.tv_sec * 1e9 + t.tv_nsec;
}

int main(void)
{
    for (unsigned i = 0; i < SIZE; i++)
        next[i] = (i + 1) % SIZE;

    uint64_t a = read_tsc();
    uint64_t b = __rdtsc();

    printf("Inline rdtsc: %llu\n",
           (unsigned long long)a);

    printf("Intrinsic rdtsc: %llu\n",
           (unsigned long long)b);

    double ns1 = now_ns();
    uint64_t t1 = start_tsc();

    for (unsigned i = 0; i < N; i++)
        __asm__ volatile("");

    uint64_t t2 = stop_tsc();
    double ns2 = now_ns();

    printf("Empty loop: %.3f TSC ticks/iteration\n",
           (double)(t2 - t1) / N);

    printf("Empty loop: %.3f ns/iteration\n",
           (ns2 - ns1) / N);

    unsigned index = 0;

    ns1 = now_ns();
    t1 = start_tsc();

    for (unsigned i = 0; i < N; i++)
        index = next[index];

    t2 = stop_tsc();
    ns2 = now_ns();

    sink = index;

    printf("Dependent memory loop: %.3f TSC ticks/iteration\n",
           (double)(t2 - t1) / N);

    printf("Dependent memory loop: %.3f ns/iteration\n",
           (ns2 - ns1) / N);

    return 0;
}
