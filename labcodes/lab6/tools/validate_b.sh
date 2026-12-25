#!/usr/bin/env bash
# Run the RR checks in a disposable copy. No Stride dependency.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/../report/logs"
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R . "$tmp/"
cd "$tmp"
make clean >/dev/null
make -j4 >"$out/b-build.log" 2>&1
run() {
    timeout 20 make qemu </dev/null 2>&1 | tee "$out/b-$1.log"
}
check_end() {
    grep -q 'main: wait pids over' "$1"
    grep -q 'init check memory pass' "$1"
    grep -q 'initproc exit' "$1"
    test "$(grep -c 'kernel panic' "$1")" = 1
}
run run
check_end "$out/b-run.log"

# Copy only the course RR test, leaving the original file intact.
f=kern/schedule/sched.c
sed '/^void test_lab6_stride_scheduler/,$d' tools/test_lab6.c >> "$f"
cat >> "$f" <<'EOF'
static void check_rr(void)
{
    static struct proc_struct a, b;
    static struct run_queue q;
    struct sched_class *s = &default_sched_class;
    test_lab6_rr_scheduler();
    s->init(&q);
    q.max_time_slice = 3;
    list_init(&a.run_link);
    list_init(&b.run_link);
    assert(!s->pick_next(&q) && !q.proc_num);
    s->enqueue(&q, &a);
    assert(a.time_slice == 3 && a.rq == &q);
    b.time_slice = 4;
    s->enqueue(&q, &b);
    assert(b.time_slice == 3 && b.rq == &q);
    assert(s->pick_next(&q) == &a && s->pick_next(&q) == &a && q.proc_num == 2);
    s->dequeue(&q, &a);
    assert(!a.rq && list_empty(&a.run_link) && q.proc_num == 1);
    s->proc_tick(&q, &a);
    assert(a.time_slice == 2 && !a.need_resched);
    s->enqueue(&q, &a);
    assert(a.time_slice == 2 && s->pick_next(&q) == &b);
    s->dequeue(&q, &b);
    assert(s->pick_next(&q) == &a);
    s->dequeue(&q, &a);
    assert(!s->pick_next(&q) && !q.proc_num);
    s->proc_tick(&q, &a);
    s->proc_tick(&q, &a);
    s->proc_tick(&q, &a);
    assert(a.time_slice == 0 && a.need_resched);
    cprintf("[B] FIFO, peek, empty, count, slice and tick PASS\n");
    // DUPLICATE
}
EOF
sed -i '1i static void check_rr(void);' "$f"
sed -i '/sched_class->init(rq);/a\    check_rr();' "$f"
sed -i '/sched_class_dequeue(next);/a\        static int samples; if (next->pid >= 3 \&\& samples++ < 10) cprintf("[B] dispatch pid=%d slice=%d waiting=%d\\n", next->pid, next->time_slice, rq->proc_num);' "$f"
make -j4 >/dev/null
run trace
check_end "$out/b-trace.log"
grep -Fq '[Test RR Scheduler] PASS' "$out/b-trace.log"
grep -Fq '[B] FIFO' "$out/b-trace.log"
test "$(grep -Fc '[B] dispatch' "$out/b-trace.log")" = 10

sed -i 's@// DUPLICATE@s->enqueue(\&q, \&a); s->enqueue(\&q, \&a);@' "$f"
make -j4 >/dev/null
run duplicate
grep -Fq 'assertion failed: list_empty(&proc->run_link)' "$out/b-duplicate.log"
echo '[B] duplicate enqueue rejected as expected'
