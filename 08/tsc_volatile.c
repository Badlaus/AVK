#include <stdint.h>

static inline uint64_t tsc_plain(void)
{
    uint32_t lo, hi;

    __asm__("rdtsc" : "=a"(lo), "=d"(hi));

    return ((uint64_t)hi << 32) | lo;
}

static inline uint64_t tsc_volatile(void)
{
    uint32_t lo, hi;

    __asm__ volatile("rdtsc"
                     : "=a"(lo), "=d"(hi));

    return ((uint64_t)hi << 32) | lo;
}

static inline uint64_t tsc_memory(void)
{
    uint32_t lo, hi;

    __asm__ volatile("rdtsc"
                     : "=a"(lo), "=d"(hi)
                     :
                     : "memory");

    return ((uint64_t)hi << 32) | lo;
}

uint64_t diff_plain(void)
{
    uint64_t a = tsc_plain();
    uint64_t b = tsc_plain();

    return b - a;
}

uint64_t diff_volatile(void)
{
    uint64_t a = tsc_volatile();
    uint64_t b = tsc_volatile();

    return b - a;
}

uint64_t diff_memory(void)
{
    uint64_t a = tsc_memory();
    uint64_t b = tsc_memory();

    return b - a;
}
