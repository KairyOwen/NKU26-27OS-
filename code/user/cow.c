#include <stdio.h>
#include <ulib.h>

static volatile int shared[1024] __attribute__((aligned(4096)));
static volatile int status_page[1024] __attribute__((aligned(4096)));

int main(void) {
    shared[0] = 11;
    int pid = fork(), status;
    assert(pid >= 0);
    if (pid == 0) {
        assert(shared[0] == 11);
        shared[0] = 22;
        int grandchild = fork();
        assert(grandchild >= 0);
        if (grandchild == 0) {
            shared[0] = 33;
            exit(7);
        }
        assert(waitpid(grandchild, &status) == 0 && status == 7);
        assert(shared[0] == 22);
        exit(9);
    }
    assert(waitpid(pid, &status) == 0 && status == 9);
    assert(shared[0] == 11);
    shared[0] = 44;
    cprintf("[COW user] nested fork, child writes, parent isolation: PASS\n");

    shared[0] = 71;
    pid = fork();
    assert(pid >= 0);
    if (pid == 0) {
        for (int i = 0; i < 12; i++) yield();
        assert(shared[0] == 71);
        exit(0);
    }
    shared[0] = 72;
    assert(waitpid(pid, &status) == 0 && status == 0);
    assert(shared[0] == 72);
    cprintf("[COW user] parent writes while child retains snapshot: PASS\n");

    // Keep this page untouched after fork so only wait's kernel write splits it.
    status_page[0] = 55;
    pid = fork();
    assert(pid >= 0);
    if (pid == 0) {
        for (int i = 0; i < 20; i++) yield();
        assert(status_page[0] == 55);
        exit(0);
    }
    int writer = fork();
    assert(writer >= 0);
    if (writer == 0) exit(66);
    assert(waitpid(writer, (int *)&status_page[0]) == 0);
    assert(status_page[0] == 66);
    assert(waitpid(pid, &status) == 0 && status == 0);
    cprintf("[COW user] kernel wait copyout preserves sibling snapshot: PASS\n");

    pid = fork();
    assert(pid >= 0);
    if (pid == 0) {
        *(volatile unsigned char *)(uintptr_t)main = 0;
        panic("read-only code write unexpectedly succeeded");
    }
    assert(waitpid(pid, &status) == 0 && status != 0);
    cprintf("[COW user] genuine read-only code remains protected: PASS\n");
    cprintf("cow pass.\n");
    return 0;
}
