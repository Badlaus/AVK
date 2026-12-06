#include <stdint.h>

#define HANDLER(i)                         \
    __attribute__((noipa))                 \
    uint64_t handler##i(uint64_t x)        \
    {                                      \
        return x + (i) + 1;                \
    }

HANDLER(0)
HANDLER(1)
HANDLER(2)
HANDLER(3)
HANDLER(4)
HANDLER(5)
HANDLER(6)
HANDLER(7)


__attribute__((cold, noipa))
uint64_t handler_error(unsigned id, uint64_t x)
{
    (void)id;
    (void)x;
    return 0;
}

typedef uint64_t (*handler_fn)(uint64_t);

static handler_fn const handlers[8] = {
    handler0, handler1, handler2, handler3,
    handler4, handler5, handler6, handler7
};

uint64_t dispatch_switch(unsigned id, uint64_t x)
{
    uint64_t result;

    switch (id) {
        case 0: result = handler0(x); break;
        case 1: result = handler1(x); break;
        case 2: result = handler2(x); break;
        case 3: result = handler3(x); break;
        case 4: result = handler4(x); break;
        case 5: result = handler5(x); break;
        case 6: result = handler6(x); break;
        case 7: result = handler7(x); break;
        default: return handler_error(id, x);
    }

    return result + 1;
}

uint64_t dispatch_indirect(unsigned id, uint64_t x)
{
    if (id >= 8)
        return handler_error(id, x);

    return handlers[id](x) + 1;
}

uint64_t dispatch_direct(unsigned id, uint64_t x)
{
    (void)id;

    return handler0(x) + 1;
}
