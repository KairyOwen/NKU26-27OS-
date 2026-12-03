# Lab5 A → B 交接说明

A 张哲宇（2412101）已于 2026-12-01 完成基础适配、双向 Trap 恢复与模块一系统调用。B 刘梓涵继续模块二；C 李镕吉继续模块三/四并最终集成，A 最后审核提交。

## 已实现

- 物理初始化与当前包要求的 First-Fit；页映射操作及中间表失败回滚。
- 通用 copy_thread/proc_run/proc_init/cpu_idle、schedule、switch_to；依赖 B/C 的创建与生命周期尚未补齐。
- U/S 双向 RESTORE_ALL、Trap 参数转接、用户 ecall、九个 sys_* 与分发。
- 用户库固定参数/寄存器 ABI，wait/exec 指针检查，实际 Sv39 print_pgdir。

原始 SAVE_ALL、forkrets、正式 init.c、Makefile、评分和测试未改；B/C 的 YOUR CODE 标记原样保留。原 basic_check/default_check 及页表测试保留不改。

## 核实结果与限制

已在 WSL/QEMU 4.1.1 实际验证 S 返回、32 次用户 syscall 往返、九个接口转发、负返回、非法编号/指针、内核栈位置与 sscratch，以及 U 态读取内核页后进入退出入口。原内存/VMA 自检及原始 test_lab5_syscall 通过。

阶段的 do_fork/do_wait/do_execve/do_exit 等是 tools/a_stage_init.c 中的测试替身，只进入临时测试构建；不能复制它们到正式 proc.c，更不能把固定返回 PID 或 SBI 关机当成真实复制/退出。测试 schedule 也仅计数，不执行切换。完整 Lab5 尚不能链接运行，需 B/C 补齐。

## B 的实现接口约定

1. proc_init 在 A 的 lab4 区域已补，依赖 B 提供 static alloc_proc/init_main 与 kernel_thread；不要再重复定义 proc_init。copy_thread、forkret、setup_kstack 等供 B/C 复用。
2. 模块二散布在 proc.c 多个 function2/update 标记；保留 A 的 lab4 区域及 C 的 function3/4。
3. kernel_execve 使用当前内核栈上的合法 Trap 帧接入 __trapret；恢复 U 时 sscratch 自动取帧末端，所以帧位置必须位于可继续使用的内核栈。
4. sys_wait 对非空 code_store 做 VMA 可写检查，do_wait 仍应有自己的完整校验与 copy_to_user；sys_exec 对 name/binary 做可读区间检查，do_execve 仍要安全保留参数、校验/复制并处理旧 mm。
5. fork ABI：clone_flags=0，stack=当前用户 sp，tf=当前 Trap 帧；fork 父/子返回值由 C 的 do_fork/copy_thread 配合完成。
6. timer 每 100 ticks 设置 need_resched；现成 trap() 在返回用户前执行退出标志/重调度检查。A 未运行 timer 抢占测试，C 集成后验证 spin/kill。
7. 用户未知异常在预映射阶段走 do_exit(-E_KILLED)，不是直接 panic 内核；内核未知异常仍诊断并 panic。
8. sys_exec 包装使用四个参数 name/len/binary/size；内核首次 exec 可直接走 B 的 kernel_execve/do_execve 链，无需伪造 U ecall。

## 编译与证据

本次 common proc.c/switch.S/sched.c 已单独编译，缺少 B 的 alloc_proc/init_main 会出现预期静态函数未定义警告，不能当成最终可链接版本。kmalloc.c 的框架类型转换警告也保留在真实日志中。

报告、提示词及日志位于 report/。本人章节为 A_report.md，与当前阶段 report.md 一致，供 C 合并时使用。四张真实 GUI 截图已归档并在报告引用；完整评分尚未运行，不填写满分。

## Ubuntu 复现

Windows PowerShell 可先输入 `wsl -d Ubuntu-24.04`，以下全部在 Ubuntu 执行：

```bash
cd /mnt/c/Users/Lenovo/Documents/Codex/lab5-planning/deliverable/code
bash tools/validate_a.sh env
bash tools/validate_a.sh check
bash tools/validate_a.sh fault
```

依次截图为 lab5_a_env.png、lab5_a_check.png、lab5_a_fault.png。check 显示真实 U 往返与 ABI PASS，fault 显示非法内核读处理入口 PASS。正常会自动关机并回到 shell，末尾重复 PASS 为 grep 汇总。

脚本仅在 /tmp 临时副本替换入口并排除 process/schedule 源目录，注入 A 专用测试用户镜像；正式文件不被覆盖，日志直接写到 report/logs。不要用这套阶段入口运行原 grade，也不要把测试 U 镜像当成 B 已完成 ELF 装载的证据。

B 完成后交累计完整目录、本人章节、提示词、wait/exit 与 ELF 现场约定给 C。C 在此基础上完成普通 fork 和退出回收，再进行原始全部用户程序评分与最终截图。
