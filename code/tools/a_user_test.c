/* Synthetic U-mode ABI test, not a fork/exec/wait lifecycle implementation. */
#include <defs.h>
#include <syscall.h>
#include <error.h>

static int raw_call(uintptr_t num, uintptr_t x1, uintptr_t x2,
                    uintptr_t x3, uintptr_t x4, uintptr_t x5) {
    register uintptr_t a0 asm("a0") = num;
    register uintptr_t a1 asm("a1") = x1;
    register uintptr_t a2 asm("a2") = x2;
    register uintptr_t a3 asm("a3") = x3;
    register uintptr_t a4 asm("a4") = x4;
    register uintptr_t a5 asm("a5") = x5;
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
                 "r"(a4), "r"(a5) : "memory");
    return (int)a0;
}

void _start(void) __attribute__((section(".text.entry"), noreturn));
void _start(void) {
#ifdef A_TEST_FAULT
    (void)sys_getpid();
    volatile uintptr_t value = *(const volatile uintptr_t *)0xffffffffc0200000ULL;
    (void)value;
    sys_exit(1);
    while (1) {}
#endif
    volatile uintptr_t guard1 = 0x123456789abcdef0ULL;
    volatile uintptr_t guard2 = 0xfeedfacecafebeefULL;
    int status = 0;
    for (int i = 0; i < 32; i++) {
        if (sys_getpid() != 42) status |= 1;
    }
    if (sys_putc('A') != 0) status |= 2;
    if (sys_pgdir() != 0) status |= 2;
    if (sys_yield() != -E_BUSY) status |= 4;
    if (sys_kill(77) != -E_BAD_PROC) status |= 8;
    if (sys_fork() != 123) status |= 16;
    if (sys_wait(123, 0) != -E_BAD_PROC) status |= 32;
    if (sys_wait(123, (int *)0xffffffffc0200000ULL) != -E_INVAL) status |= 64;
    if (raw_call(4, 0xffffffffc0200000ULL, 4, 0, 4, 0) != -E_INVAL) status |= 128;
    if (raw_call(4, 0x800000, 4, 0x800000, 4, 0) != -E_UNIMP) status |= 256;
    if (raw_call(0, 1, 2, 3, 4, 5) != -E_INVAL ||
        raw_call(5, 1, 2, 3, 4, 5) != -E_INVAL ||
        raw_call(~(uintptr_t)0, 1, 2, 3, 4, 5) != -E_INVAL) status |= 512;
    if (guard1 != 0x123456789abcdef0ULL || guard2 != 0xfeedfacecafebeefULL) status |= 1024;
    sys_exit(status);
    while (1) {}
}
