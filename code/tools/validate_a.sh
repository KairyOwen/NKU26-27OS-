#!/usr/bin/env bash
set -euo pipefail
src="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$src/../report/logs"
logs="$(cd "$src/../report/logs" && pwd)"
QEMU="${QEMU:-$HOME/opt/qemu-4.1.1/bin/qemu-system-riscv64}"
version="$("$QEMU" --version)"
[[ "$version" == 'QEMU emulator version 4.1.1'* ]] || { echo 'QEMU 4.1.1 required'; exit 1; }
if [[ "${1:-}" == env ]]; then
    { date -Is; uname -a; "$QEMU" --version | sed -n '1p';
      riscv64-unknown-elf-gcc --version | sed -n '1p';
      gdb-multiarch --version | sed -n '1p'; make --version | sed -n '1p'; } | tee "$logs/a-env.log"
    exit 0
fi
mode="${1:-}"
[[ "$mode" == check || "$mode" == fault ]] || { echo 'Usage: bash tools/validate_a.sh env|check|fault'; exit 1; }
defines=()
if [[ "$mode" == fault ]]; then defines=(-DA_TEST_FAULT); fi
stage="$(mktemp -d /tmp/lab5-a.XXXXXX)"
trap 'rm -rf -- "$stage"' EXIT
cp -R "$src/." "$stage/"
cp "$src/tools/a_stage_init.c" "$stage/kern/init/init.c"
mkdir -p "$stage/kern/a_test"
cp "$src/tools/a_user_blob.S" "$stage/kern/a_test/"
cp "$src/tools/test_lab5.c" "$src/tools/test_lab5.h" "$stage/kern/a_test/"
cd "$stage"
riscv64-unknown-elf-gcc "${defines[@]}" -mcmodel=medany -O2 -nostdlib -nostdinc \
    -fno-builtin -fno-stack-protector -msmall-data-limit=0 \
    -Ilibs -Iuser/libs -T tools/a_user.ld \
    tools/a_user_test.c user/libs/syscall.c -o a-user.elf
riscv64-unknown-elf-objcopy -O binary a-user.elf a-user.bin
make clean
make obj/kern/process/proc.o obj/kern/process/switch.o obj/kern/schedule/sched.o \
    2>&1 | tee "$logs/a-$mode-foundation-build.log"
make KSRCDIR='kern/init kern/libs kern/debug kern/driver kern/trap kern/mm kern/syscall kern/a_test' \
    USRCDIR= ULIBDIR= "DEFS=${defines[*]}" 2>&1 | tee "$logs/a-$mode-build.log"
timeout --kill-after=3s 30s "$QEMU" -machine virt -nographic -bios default \
    -device loader,file=bin/ucore.img,addr=0x80200000 -monitor none </dev/null 2>&1 | tee "$logs/a-$mode-run.log"
! grep -Eqi 'kernel panic|assertion failed' "$logs/a-$mode-run.log"
grep -F '[A] S-mode breakpoint return and sscratch zero: PASS' "$logs/a-$mode-run.log"
grep -F '[Test Syscall] PASS' "$logs/a-$mode-run.log"
if [[ "$mode" == fault ]]; then
    grep -F '[A] illegal U-mode kernel-memory read routed to process exit: PASS' "$logs/a-$mode-run.log"
else
    grep -F '[A] real U-mode ecall/sret, repeat calls and kernel stack: PASS' "$logs/a-$mode-run.log"
    grep -F '[A] syscall ABI, argument forwarding, negative returns, invalid IDs/pointers: PASS' "$logs/a-$mode-run.log"
    grep -F '[A] user Trap-return need_resched hook: PASS' "$logs/a-$mode-run.log"
fi
