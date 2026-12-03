/* Isolated test doubles replace B/C functions in the temporary test tree only. */
#include <defs.h>
#include <string.h>
#include <assert.h>
#include <console.h>
#include <dtb.h>
#include <intr.h>
#include <trap.h>
#include <pmm.h>
#include <vmm.h>
#include <proc.h>
#include <sched.h>
#include <sbi.h>
#include <stdio.h>
#include <error.h>

list_entry_t proc_list;
struct proc_struct *idleproc, *initproc, *current;
static struct proc_struct test_proc;
static uintptr_t saved_kernel_sp;
static unsigned fork_calls, wait_calls, exec_calls, kill_calls, yield_calls, schedule_calls;
extern unsigned char a_user_start[], a_user_end[];
extern void forkrets(struct trapframe *tf);
extern void test_lab5_syscall(void);

void schedule(void) {
    assert(current == &test_proc && current->need_resched);
    current->need_resched = 0;
    schedule_calls++;
}
int do_fork(uint32_t flags, uintptr_t stack, struct trapframe *tf) {
    assert(flags == 0 && stack == tf->gpr.sp && tf == current->tf);
    assert(stack < USERTOP && !(tf->status & SSTATUS_SPP));
    fork_calls++;
    return 123;
}
int do_wait(int pid, int *store) {
    assert(pid == 123 && store == NULL);
    wait_calls++;
    return -E_BAD_PROC;
}
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size) {
    assert((uintptr_t)name == 0x800000 && len == 4);
    assert((uintptr_t)binary == 0x800000 && size == 4);
    exec_calls++;
    return -E_UNIMP;
}
int do_yield(void) { yield_calls++; current->need_resched = 1; return -E_BUSY; }
int do_kill(int pid) { assert(pid == 77); kill_calls++; return -E_BAD_PROC; }
int do_exit(int code) {
#ifdef A_TEST_FAULT
    assert(code == -E_KILLED);
    assert(!(current->tf->status & SSTATUS_SPP));
    assert(current->tf->cause == 13);
    assert((uintptr_t)current->tf + sizeof(struct trapframe) == saved_kernel_sp);
    cprintf("[A] illegal U-mode kernel-memory read routed to process exit: PASS\n");
    sbi_shutdown();
    while (1) {}
#endif
    assert(code == 0);
    assert(fork_calls == 1 && wait_calls == 1 && exec_calls == 1);
    assert(kill_calls == 1 && yield_calls == 1);
    assert(schedule_calls == 1);
    assert(current->tf->gpr.sp < USERTOP);
    assert((uintptr_t)current->tf + sizeof(struct trapframe) == saved_kernel_sp);
    assert(read_csr(sscratch) == 0);
    cprintf("\n[A] real U-mode ecall/sret, repeat calls and kernel stack: PASS\n");
    cprintf("[A] syscall ABI, argument forwarding, negative returns, invalid IDs/pointers: PASS\n");
    cprintf("[A] user Trap-return need_resched hook: PASS (test scheduler, no switch)\n");
    cprintf("[A] TEST DOUBLES ONLY for B/C lifecycle functions; fork/exec/exit not implemented here\n");
    sbi_shutdown();
    while (1) {}
}

int kern_init(void) __attribute__((noreturn));
int kern_init(void) {
    extern char edata[], end[];
    memset(edata, 0, end - edata);
    intr_disable();
    dtb_init();
    cons_init();
    idt_init();
    pmm_init();
    vmm_init();
    asm volatile("ebreak");
    assert(read_csr(sscratch) == 0);
    cprintf("[A] S-mode breakpoint return and sscratch zero: PASS\n");
    memset(&test_proc, 0, sizeof(test_proc));
    test_proc.pid = 42;
    test_proc.mm = mm_create();
    assert(test_proc.mm != NULL);
    test_proc.mm->pgdir = boot_pgdir_va;
    assert(mm_map(test_proc.mm, 0x800000, PGSIZE, VM_READ | VM_EXEC, NULL) == 0);
    assert(mm_map(test_proc.mm, 0x900000, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    struct Page *code = pgdir_alloc_page(boot_pgdir_va, 0x800000, PTE_U | PTE_R | PTE_X);
    struct Page *stack = pgdir_alloc_page(boot_pgdir_va, 0x900000, PTE_U | PTE_R | PTE_W);
    assert(code && stack && a_user_end - a_user_start <= PGSIZE);
    memcpy(page2kva(code), a_user_start, a_user_end - a_user_start);
    asm volatile(".option push\n.option arch,+zifencei\nfence.i\n.option pop" ::: "memory");
    current = &test_proc;
    test_lab5_syscall();
    struct trapframe tf;
    memset(&tf, 0, sizeof(tf));
    tf.epc = 0x800000;
    tf.gpr.sp = 0x901000;
    tf.status = read_csr(sstatus) & ~(SSTATUS_SPP | SSTATUS_SIE | SSTATUS_SPIE);
    saved_kernel_sp = (uintptr_t)&tf + sizeof(tf);
    cprintf("[A] entering synthetic user program; B/C modules excluded\n");
    forkrets(&tf);
    panic("forkrets unexpectedly returned");
}
