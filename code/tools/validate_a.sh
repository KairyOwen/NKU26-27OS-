#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
out="$PWD/../report/logs"
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R . "$tmp/"
cd "$tmp"
export PATH="$HOME/opt/qemu-4.1.1/bin:$PATH"
make clean >/dev/null
sed -i '/function2/,$d' kern/schedule/default_sched.c
cat >>kern/schedule/default_sched.c <<'EOF'

#include <stdio.h>
static void start(struct run_queue *q) {
    list_init(&q->run_list);
    q->proc_num=0;
}
static void add(struct run_queue *q,struct proc_struct *p) {
    assert(!p->rq && list_empty(&p->run_link) && p!=idleproc);
    if (!p->runs) {
        assert(!p->time_slice && !p->lab6_stride && p->lab6_priority==1);
        assert(!p->lab6_run_pool.left && !p->lab6_run_pool.right && !p->lab6_run_pool.parent);
        if (p->pid==1) cprintf("[A] PCB initial state PASS\n");
    }
    list_add_before(&q->run_list,&p->run_link);
    p->rq=q;
    q->proc_num++;
}
static void take(struct run_queue *q,struct proc_struct *p) {
    assert(p->rq==q && q->proc_num);
    list_del_init(&p->run_link);
    p->rq=NULL;
    q->proc_num--;
}
static struct proc_struct *pick(struct run_queue *q) {
    assert((q->proc_num==0)==list_empty(&q->run_list));
    return q->proc_num ? le2proc(list_next(&q->run_list),run_link) : NULL;
}
static void tick(struct run_queue *q,struct proc_struct *p) {
    static unsigned seen;
    assert(p==current && p!=idleproc && !p->rq);
    if (++seen==5) cprintf("[A] timer dispatch PASS\n");
    p->need_resched=1;
}
struct sched_class default_sched_class={"A_probe",start,add,take,pick,tick};
EOF
echo "[1/2] Building Lab6..."
make -j4 build-priority >"$out/a-build.log" 2>&1 || { tail -45 "$out/a-build.log"; exit 1; }
echo "[2/2] Running QEMU (up to 20s)..."
log="$tmp/run.log"
rc=0
timeout 20s stdbuf -oL qemu-system-riscv64 -machine virt -nographic -bios default -device loader,file=bin/ucore.img,addr=0x80200000 >"$log" 2>&1 || rc=$?
if [[ ! -s "$log" ]]; then
    echo "QEMU produced no output (exit $rc). Previous log retained."
    exit 1
fi
tail -32 "$log"
[[ $rc == 124 || $rc == 0 ]]
for s in 'sched class: A_probe' '[A] PCB initial state PASS' '[A] timer dispatch PASS' 'sched result:' 'init check memory pass.'; do grep -Fq "$s" "$log"; done
grep -Fq 'initproc exit.' "$log"
[[ $(grep -c 'kernel panic' "$log") == 1 ]]
newlog=$(mktemp "$out/.a-run.XXXXXX")
cp "$log" "$newlog"
mv -f "$newlog" "$out/a-run.log"
echo 'Lab6 A framework PASS (temporary probe only)'
