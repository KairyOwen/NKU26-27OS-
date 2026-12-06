#!/usr/bin/env bash
set -euo pipefail
src="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$src/../report/logs"
logs="$(cd "$src/../report/logs" && pwd)"
export PATH="$HOME/opt/qemu-4.1.1/bin:$PATH"
qemu-system-riscv64 --version | head -n 1 | grep -F 'version 4.1.1'
stage="$(mktemp -d /tmp/lab5-cow.XXXXXX)"
trap 'rm -rf -- "$stage"' EXIT
cp -R "$src/." "$stage/"
cp "$src/tools/cow_check.c" "$stage/kern/mm/cow_check.c"
python3 - "$stage/kern/init/init.c" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
s = p.read_text()
anchor = '    vmm_init();'
assert s.count(anchor) == 1
s = 'extern void cow_check(void);\n' + s
s = s.replace(anchor, '    cow_check();\n' + anchor)
p.write_text(s)
PY
cd "$stage"
make clean >"$logs/cow-build.log" 2>&1
make build-cow >>"$logs/cow-build.log" 2>&1
set +e
timeout --kill-after=3s 25s qemu-system-riscv64 -machine virt -nographic -bios default \
  -device loader,file=bin/ucore.img,addr=0x80200000 -monitor none </dev/null 2>&1 | tee "$logs/cow-run.log"
result=${PIPESTATUS[0]}
set -e
[[ "$result" == 0 || "$result" == 124 ]]
! grep -F 'assertion failed' "$logs/cow-run.log"
if grep -Fq 'kernel panic' "$logs/cow-run.log"; then
    [[ "$(grep -Fc 'kernel panic' "$logs/cow-run.log")" == 1 ]]
    grep -F 'initproc exit.' "$logs/cow-run.log"
fi
for pattern in \
 '[COW kernel] shared PPN/refcount' \
 '[COW kernel] copy OOM atomicity' \
 '[COW kernel] read-only VMA rejects' \
 '[COW kernel] unsafe-alias model reproduced' \
 '[COW kernel] page-table OOM and complete teardown' \
 '[COW user] nested fork, child writes' \
 '[COW user] parent writes while child' \
 '[COW user] kernel wait copyout preserves' \
 '[COW user] genuine read-only code remains' \
 'cow pass.' 'init check memory pass.'; do
    grep -F "$pattern" "$logs/cow-run.log"
done
echo 'COW focused validation: PASS' | tee "$logs/cow-result.log"
