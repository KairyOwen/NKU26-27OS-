# 操作系统实验报告

## 实验基本信息

| 项目 | 内容 |
|---|---|
| 实验名称 | Lab5：用户程序 |
| 小组成员 | 2412101-张哲宇、2410683-刘梓涵、2411310-李镕吉 |
| A 阶段完成日期 | 2026-12-01 |
| B 阶段完成日期 | 2026-12-02 |
| C 阶段完成日期 | 2026-12-03 |
| 完整实验状态 | 已完成，评分 130/130 |
| COW Challenge 补充日期 | 2026-12-06，专项通过，修改后原始评分仍为 130/130 |

### 小组分工

| 成员 | 负责练习/模块 |
|---|---|
| A 张哲宇 | 前置实验适配，双向 Trap 返回，模块一系统调用；协助最终联调并审核提交 |
| B 刘梓涵 | 模块二：首次用户进程、ELF/exec 装载与 wait |
| C 李镕吉 | 模块三 fork 复制、模块四退出控制；最终集成、测试及文档合并 |

按 A → B → C 接力完成。A 完成基础适配与系统调用，B 完成首次用户进程与 exec/wait，C 完成 fork/exit/yield/kill 与最终集成。本文档为合并后的完整实验报告。

## 一、实验目的

1. 把纯内核 Trap 恢复扩展到 U/S 双向返回，保证用户栈与内核栈正确切换。
2. 建立用户库到内核分发表的系统调用路径，统一编号、参数与返回值。
3. 保留 Lab5 新增的进程树、mm 和用户空间接口，为后续 exec/fork/exit 提供基础。
4. 用真实用户态运行和错误输入检验接口，同时区分阶段测试与完整生命周期验收。

## 二、实验环境

| 项目 | 本次实测 |
|---|---|
| 平台 | WSL Ubuntu-24.04，Linux 6.18.33.2-microsoft-standard-WSL2 |
| 模拟器 | 源码编译的 QEMU 4.1.1 |
| 固件 | OpenSBI v0.4 |
| 编译器 | riscv64-unknown-elf-gcc 13.2.0 |
| 调试工具 | GDB 15.1 |
| 构建工具 | GNU Make 4.3 |

环境证据为 `logs/a-env.log`，目标测试直接运行 RISC-V 内核，不以 Windows 宿主测试替代。

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|---|---|---|---|
| 张哲宇 | Codex 桌面应用 | 未记录具体版本 | 协助适配、实现和 WSL 验证 |
| 刘梓涵 | DeepSeek Harness | DeepSeek-V4.1-Flash | B 阶段 |
| 李镕吉 | Claude Code (Anthropic) | Claude 4 (Opus/Sonnet) | C 阶段 |

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

完整 Lab5 沿系统调用、首个用户程序、进程复制、进程退出四条线建立用户程序生命周期。用户侧把请求放入约定寄存器，经 ecall 进入内核；Trap 保存现场并把请求交给 syscall；do_* 实现真正的进程管理；返回结果写入 Trap 帧，经 sret 继续用户执行。

A 阶段建立这条链的入口与返回机制。B/C 再填入程序装载、真实复制、等待与资源回收语义。系统调用包装函数能把请求送到 do_fork，并不代表 do_fork 已正确复制进程。

### 2.2 功能的逐步实现

1. 按 Lab5 接口恢复物理页管理、映射维护、通用线程和调度基础，保留新增进程树字段及 B/C 标记。
2. 对照新版 SAVE_ALL 扩展 RESTORE_ALL，使返回 U/S 两种情况都满足 sscratch 和 sp 约定。
3. 实现用户 ecall 转接、分发表、sys_* 包装与错误返回，修正用户库的参数和宽度问题。
4. 临时构建一个最小 U 态程序，以接口替身验证 A 的实际 ABI、Trap 栈与权限边界；正式启动入口不被测试覆盖。
5. B 实现首次用户装载，C 实现复制和退出后，统一完成完整测试。最终评分 130/130。

## 四、实验内容与实现

### 前置功能：Lab2/3/4 适配

**负责人：** 2412101-张哲宇。

本包 default_pmm.c 的原测试针对 First-Fit，因此恢复 First-Fit 而非机械沿用 Lab4 的 Best-Fit。保留原 basic_check/default_check，按地址维护空闲块并合并相邻空闲区。当前头文件把 free_area 声明为 extern，定义必须有外部链接，不能沿用上一版本的 static。

page_init 从 DTB 获取范围，校验基址、大小和溢出，将管理上界限制在框架允许范围；在 end 后放置 Page 描述符，保留固件、内核和元数据，只登记完整空闲页。迁移 page_insert/page_remove 时复用本包已有 page_remove_pte，不重复定义；保留上次 get_pte 对本次新建中间页表的失败回滚。

proc.c 的 lab4 区域恢复 copy_thread、proc_run、proc_init、cpu_idle，schedule 和 switch_to 按当前结构实现通用切换。alloc_proc/kernel_thread 的 Lab5 更新留 B，copy_mm/do_fork 留 C。proc_init 依赖 B 的 alloc_proc/init_main，现阶段仅编译其目标文件核对接口，未把它用于完整启动。

copy_thread 组织内核栈上的 Trap 帧和 forkret 上下文，proc_run 用 Sv39 页号写 satp 后切换；新增 wait_state、进程树、mm 引用逻辑由本包保留，不能用旧 proc.c 整文件覆盖。

### 功能模块一：用户态系统调用

**负责人：** 2412101-张哲宇。

**函数与文件：** exception_handler（trap.c）、syscall 及九个 sys_*（kern/syscall/syscall.c），以及配套的 RESTORE_ALL 和用户库 syscall 封装。

#### 模块功能与 spec

本包 ABI 用 a0 表示系统调用号，a1～a5 表示参数，返回值写回 a0。识别 CAUSE_USER_ECALL 后先将 epc 加 4，再分发，使返回后不重复执行 ecall。编号越界、负编号和空分发表槽位统一返回 -E_INVAL。

sys_* 将参数交给 do_exit/do_fork/do_wait/do_execve/do_yield/do_kill，getpid 读取 current->pid，putc 调用 cputchar，pgdir 打印实际活动页表。fork 使用当前用户 sp 和 Trap 帧；wait 非空退出码指针须可写，exec 的名称与二进制区间须可读。完整参数复制、ELF 校验和生命周期仍由 B/C 的 do_* 完成，包装检查不替代底层检查。

#### 用户/内核双向 Trap 恢复

SAVE_ALL 已提供栈交换：U 态进入时 sscratch 保存内核栈，交换后用内核栈保存帧；S 态进入时 sscratch 为零，继续使用原内核栈。其原文保持不变。

RESTORE_ALL 恢复 sstatus/sepc 后检查保存的 SPP：返回 U 态时把当前帧末端设为 sscratch，即下次 Trap 要用的内核栈顶；返回 S 态时 sscratch=0。通用寄存器按实际槽位恢复，sp 最后加载。__alltraps 传 a0=sp 调用 trap，forkrets 保持原文。

timer 中断重设下一事件并增加 ticks，按 100 次设置当前 need_resched；沿用 trap() 的用户返回调度与 PF_EXITING 检查。没有迁入 Lab3 自动关机策略。当前预映射阶段未实现可恢复缺页，对用户非法异常进入 do_exit，内核未知异常打印后 panic；S 态断点可跳过后继续。

#### 用户库与页表打印适配

原用户库无论实参数量都读取五个 va_arg，并用 sd 把 a0 写入 4 字节 int。改用固定五个显式参数，未使用参数补零，register asm 绑定 a0～a5，以 "+r" 标记返回寄存器，返回时按 int 类型转换，消除缺失可变参数读取和越界存储。

本包声明 print_pgdir 却未提供实现，导致 sys_pgdir 链接失败。本次补充从活动 satp 获取根表的 Sv39 遍历，区分中间表与各级叶映射，正确显示低地址用户页和高地址内核大页；未伪造固定输出。

#### 最终提示词与 spec 形成

实际用户需求为“开始做我的部分吧”，依据已确认的分工限定 A 的实现范围。实现约束围绕新版 SAVE_ALL、a0 编号 ABI、用户参数和错误返回组织，详见 prompt.md。整理的约束明确标为归纳记录，不伪称用户逐字发过这些提示词。

#### 实现迭代与真实问题

1. 基础迁移后编译发现 free_area 的 static 定义与本包 extern 声明冲突，改成当前头文件要求的全局定义。
2. sys_pgdir 链接发现 print_pgdir 未定义，补充实际 Sv39 遍历后链接通过。
3. 阶段测试用到 fence.i，而工具链默认架构未显式启用 Zifencei，在测试内联汇编局部声明该扩展；未修改全局 Makefile 或伪造返回。
4. 修正用户封装的参数/宽度问题，实际 U 态测试连续执行多次调用；后续加入 need_resched 检查和非法内核读测试，分别通过。

原 kmalloc.c 仍有整数向指针参数转换的框架警告，不影响阶段运行。

### 功能模块二：首个用户进程、exec 与 wait

**负责人：** 2410683-刘梓涵。

**函数与文件：** `alloc_proc`、`kernel_thread`、`init_main`、`user_main`、`kernel_execve`、`do_execve`、`load_icode`、`do_wait`（均位于 `kern/process/proc.c`）。

#### 模块功能与 spec

模块二负责把内核线程扩展到能装载并执行用户 ELF 程序，同时建立等待/回收机制。`alloc_proc` 在 Lab4 基础上补全新增字段：父子链 `cptr/optr/yptr`、等待状态 `wait_state`、退出码 `exit_code`、标志 `flags`，确保空 PCB 可被安全清理。`kernel_thread` 为内核线程构造初始 Trap 帧，设置 `SSTATUS_SPP` 与 `SSTATUS_SPIE`，入口为 `kernel_thread_entry`，并通过 `CLONE_VM` 共享地址空间。

`init_main` 是 init 进程的内核线程主函数：记录初始空闲页数与内核分配量，创建 `user_main`，随后循环 `do_wait(0, NULL)` 回收所有子进程。最终验证 `nr_process == 2`（仅剩 idle 与 init）、进程树为空、物理页与内核分配量均恢复到初始值。`user_main` 通过 `KERNEL_EXECVE` 宏从嵌入的内核镜像中取出用户程序二进制并调用 `kernel_execve`。

`kernel_execve` 先调用 `do_execve` 建立新地址空间，成功后切换 `satp` 到用户页表，重置通用寄存器，将 `sscratch` 设为 Trap 帧末端（供下次用户态陷入使用），最后经 `forkrets` 直接返回用户态。此路径保证内核栈上的 Trap 帧合法且可复用，不依赖伪造的用户 ecall。

`do_execve` 负责安全替换进程映像：若当前已有 `mm`，先切回内核页表，在引用计数归零后依次调用 `exit_mmap`、`put_pgdir`、`mm_destroy` 回收旧资源；随后创建新 `mm`、分配并复制内核页目录（`setup_pgdir` 复制 `boot_pgdir_va`），再调用 `load_icode` 装载 ELF。任何失败都走向 `execve_exit`，由 `do_exit(-E_KILLED)` 终止进程，避免继续执行已不存在的旧地址空间。

`load_icode` 执行实际的 ELF 解析与装载：校验 ELF 魔数、程序头范围、`p_filesz <= p_memsz`；对每个 `ELF_PT_LOAD` 段按页对齐建立 VMA，并根据段权限设置 `VM_READ/VM_WRITE/VM_EXEC`。随后逐页分配物理页，清零后按文件偏移与页面内偏移复制内容，BSS 区域由 `memset` 自动置零（因整页已清零且 `copy_len` 不超过 `p_filesz`）。最后为用户栈建立 VMA（`USTACKTOP - USTACKSIZE`，带 `VM_STACK` 标记），并设置 Trap 帧的 `epc`、`sp`、`status`（用户态、开中断）。

`do_wait` 实现父子同步与僵尸回收：按 `pid` 查找子进程，`pid == 0` 表示等待任意子。若找到僵尸子进程，将退出码写入用户提供的 `code_store`（通过 `SSTATUS_SUM` 临时允许内核写用户页）；随后 `unhash_proc`、`remove_links` 将其从哈希表和进程链移除；释放内核栈 `put_kstack` 与 PCB `kfree`。若仍有活着的子进程，当前进程置为 `PROC_SLEEPING`/`WT_CHILD` 并调度，等待子进程退出时唤醒。被 `kill` 标记 `PF_EXITING` 的等待进程，在唤醒后执行 `do_exit(-E_KILLED)` 自我终止。

#### 关键实现问题

1. **用户指针可写检查**：`do_wait` 对 `code_store` 的写入必须开启 `SSTATUS_SUM`，否则内核写用户页会触发 store page fault。`sys_wait` 包装层先用 `user_mem_check` 验证该地址所在 VMA 具有写权限，避免向无效地址写入。
2. **exec 的资源切换顺序**：`do_execve` 必须在切回 `boot_pgdir_pa` 之后再释放旧页表，防止在销毁自己正在使用的页表时发生缺页异常。
3. **栈与代码权限分离**：用户栈 VMA 带有 `VM_STACK` 标记，`copy_to_user`/`copy_from_user` 检查栈起始页不可写，防止破坏栈底保护页。
4. **ELF 非页对齐段**：`load_icode` 用 `la == start ? (ph->p_va - start) : 0` 计算页内偏移，保证代码从正确偏移开始复制，剩余空间由清零填充。

### 功能模块三：fork 复制

**负责人：** 2411310-李镕吉。

**函数与文件：** `do_fork`、`copy_mm`、`dup_mmap`（`kern/process/proc.c`、`kern/mm/vmm.c`）。

#### 模块功能与 spec

`do_fork` 创建拥有独立地址空间的子进程（普通 fork，非 `CLONE_VM`）。流程为：`alloc_proc` 分配 PCB → `setup_kstack` 分配内核栈 → `copy_mm` 复制地址空间 → `copy_thread` 设置子进程首次运行现场 → 分配 PID 并加入哈希表与进程树 → `wakeup_proc` 置为可运行。子进程的 `tf->gpr.a0` 在 `copy_thread` 中被设为 0，因此子进程从 `sys_fork` 返回 0；父进程返回子 PID。

`copy_mm` 区分三种情况：若父进程无 `mm`（内核线程），子进程也置 `mm = NULL`；若 `clone_flags & CLONE_VM`，直接共享父 `mm` 并增加引用计数；否则创建新 `mm`，复制内核页目录，再调用 `dup_mmap`。`lock_mm`/`unlock_mm` 保证复制期间父地址空间不被修改。

`dup_mmap` 遍历父进程 VMA 链表，为每个 VMA 创建对应副本并插入子进程 `mm`。最初必做版本逐页复制物理内存；2026-12-06 补充 Challenge 后改为调用 `copy_range(..., share=1)`，共享用户页，将父子原可写页标为只读 COW，首次写时复制。真正只读的页不标 COW。失败时返回错误，由 copy_mm 调用 exit_mmap 清理部分子映射，再回收根表和 mm。

#### 关键实现问题

1. **页表中间节点失败回滚**：`get_pte` 在创建中间页表（level-1/level-0 目录）失败时会回滚已分配的目录页并刷新 TLB。`page_insert` 依赖此机制，避免目录泄漏。
2. **独立写验证**：父子隔离语义保持不变；初版用深复制，当前 COW 版用共享只读与写故障拆分。新增内核 PPN/引用检查和真实 user/cow.c 验证具体机制，而不只凭数据结果推测。
3. **引用计数与共享 mm**：`CLONE_VM`（`kernel_thread` 使用）通过 `mm_count_inc` 共享地址空间，避免内核线程重复创建页表。

### 功能模块四：退出、让出与终止

**负责人：** 2411310-李镕吉。

**函数与文件：** `do_exit`、`do_yield`、`do_kill`（`kern/process/proc.c`）。

#### 模块功能与 spec

`do_exit` 终止当前进程并回收资源：禁止 `idleproc`/`initproc` 退出；切回 `boot_pgdir_pa` 后，若 `mm` 引用计数归零，依次执行 `exit_mmap`（解除所有用户页映射并释放页表）、`put_pgdir`（释放页目录）、`mm_destroy`（释放 VMA 与 `mm` 结构）。随后置状态为 `PROC_ZOMBIE` 并保存退出码，唤醒等待中的父进程。对于孤儿子进程，将其挂到 `initproc` 下由 init 接管回收；若子进程已是僵尸，同时唤醒 `initproc`。最后调用 `schedule` 永不返回。

`do_yield` 简单设置 `current->need_resched = 1`，利用 Trap 返回路径或定时器中断触发调度，进程保持 `PROC_RUNNABLE`。

`do_kill` 按 PID 查找目标进程，检查合法性（不能 kill 自己，不能 kill 非法 PID），设置 `PF_EXITING` 标志。若目标处于可中断睡眠（`WT_INTERRUPTED`），则唤醒它；目标在后续 Trap 返回或调度检查点发现 `PF_EXITING` 后自行调用 `do_exit`。kill 不直接释放目标资源，避免在目标运行中途破坏其栈和现场。

#### 关键实现问题

1. **当前内核栈不可自释放**：`do_exit` 不能释放当前进程的内核栈和 PCB，因为这些内存正被当前执行上下文使用。回收由父进程 `do_wait` 完成。
2. **僵尸进程不提前 unlink**：`do_exit` 保留进程在哈希表和进程树中的位置，直到 `do_wait` 才 `unhash_proc`/`remove_links`，确保父进程仍能找到僵尸并获取退出码。
3. **定时器抢占与 kill 的协同**：`spin` 测试中被 kill 的用户进程可能处于忙循环。`timer` 中断每 100 ticks 设置 `need_resched`，Trap 返回路径检查 `PF_EXITING` 后调用 `do_exit`，实现延迟终止。
4. **SLOB 内存泄漏修复**：`forktest` 的 `init_main` 最终断言 `nr_free_pages_store == nr_free_pages()` 失败，泄漏 3 页。根因是 SLOB 分配器 `slob_free` 仅把释放的小块插回空闲链表，从不将合并后完整的空闲页归还 PMM。修复：在 `slob_free` 中，当合并后的块页对齐且大小恰好为一页、并且由 `kfree` 触发（`size == 0`）时，将其从 SLOB 链表摘下，调用 `__slob_free_pages` 归还物理内存。此修改不影响 `slob_alloc` 自己调用 `slob_free` 添加新页的逻辑（`size == PAGE_SIZE != 0`）。

### Challenge：Copy on Write（2026-12-06 补做）

**负责人：** 张哲宇（2412101），在小组完成必做任务的最新代码上补充，不将本次贡献追记为其他成员此前已完成。

已实现 fork 只读共享、PTE_COW、写故障复制、引用为 1 时免复制恢复、页引用/TLB 维护及 OOM/部分 fork 失败清理。CLONE_VM 仍共享整个 mm。

do_wait 改用 copy_to_user，内核写用户页同样先检查 VMA、拆分 COW、重新取得当前私有页别名后复制，避免修改父子共享页。真正只读 VMA 即使错误标记 COW，也不允许升级可写。

新增 user/cow.c 与 tools/cow_check.c 验证嵌套 fork、父写/子写隔离、内核 wait copyout、只读代码保护、共享 PPN/引用、OOM、跨页写和全部资源恢复。扩展测试曾触发跨页表区间回收断言失败，修复 exit_range 的整表空检查后通过。

详细 spec、状态转换表和图、Dirty COW 相关错误模型及修复、覆盖范围见 [COW 设计与测试](./COW_设计与测试.md)。本内核缺少 GUP/madvise 等原始漏洞条件，仅受控复现“内核旧别名绕过 COW”模型，不声称完整复现 Linux CVE-2016-5195。

问题式提示词见 prompt.md 新增部分；真实证据见 logs/cow-build.log、cow-run.log、cow-result.log 和 cow-grade.log。未伪造 COW 截图，已有四张图片仍为 A 阶段历史证据。

## 五、测试与验证

所有测试均在 WSL Ubuntu-24.04、QEMU 4.1.1、OpenSBI v0.4 环境下实测，编译器为 riscv64-unknown-elf-gcc 13.2.0。

### A 阶段验证（2026-12-01）

| 检查内容 | 实际结果与证据 |
|---|---|
| 原分配器、页表和内核别名访问 | check_alloc_page/check_pgdir/check_boot_pgdir succeeded |
| kmalloc、VMA | 原始初始化与自检 succeeded |
| S 态断点返回 | PASS，sscratch 仍为零 |
| 框架原始 test_lab5_syscall | [Test Syscall] PASS |
| 真实 U 态执行与连续 ecall/sret | PASS，getpid 连续调用 32 次 |
| 参数与返回 | 覆盖 fork/wait/exec/kill/yield/putc/pgdir/exit 九个包装，核对参数与负返回值 |
| 非法编号与指针 | 0、空槽、全 1 编号返回 -E_INVAL；内核地址参数拒绝 |
| 用户栈和内核 Trap 帧 | 用户 sp 保持在低地址，陷入帧末端与保存的内核栈顶一致 |
| U 态非法读取内核页 | 实际 load page fault 进入退出处理入口，错误码正确 |

证据：logs/a-env.log、a-check-build.log、a-check-run.log、a-fault-build.log、a-fault-run.log。

![A 阶段环境](./images/lab5_a_env.png)

![A 阶段编译与镜像生成](./images/lab5_a_build.png)

![真实用户态系统调用往返验证](./images/lab5_a_check.png)

![用户非法读取内核地址验证](./images/lab5_a_fault.png)

### B/C 集成与完整评分验证（2026-12-03）

完成 B（exec/wait）与 C（fork/exit/yield/kill）集成后，运行原始 `make grade`，结果如下：

| 测试项 | 结果 | 说明 |
|---|---|---|
| badsegment | OK | 非法段访问被正确拦截 |
| divzero | OK | 除零异常进入用户态异常处理，输出 `value is -1.` 后终止 |
| softint | OK | 用户态软中断被正确拦截 |
| faultread | OK | 无效地址读触发缺页，进入 `do_exit` |
| faultreadkernel | OK | 用户态读内核地址触发权限故障，进入 `do_exit` |
| hello | OK | 首个用户程序正常输出并退出 |
| testbss | OK | BSS 段自动清零，数据正确 |
| pgdir | OK | `sys_pgdir` 打印真实 Sv39 页表 |
| yield | OK | 主动调度切换，输出顺序正确 |
| badarg | OK | 非法参数返回 `-E_INVAL`，不 panic 内核 |
| exit | OK | 进程正常退出，退出码通过 `wait` 正确回收 |
| spin | OK | 用户态自旋进程被 `kill` 正确终止 |
| forktest | OK | 32 次子进程创建/退出/回收，最终物理页完全恢复 |

**Total Score: 130/130**

2026-12-06 COW 最终实现再次运行原始 `make grade GDB=gdb-multiarch`，结果仍为 **130/130**（logs/cow-grade.log）。`bash tools/validate_cow.sh` 的全部内核/用户专项通过，输出 cow pass 与 init check memory pass；最终空闲页 31573 等于该构建基线，kallocated=0 等于基线。这些数值依赖镜像大小，其他构建不必相同。

原框架收尾会进入禁止 initproc 退出的 panic 占位，专项显式识别此已知收尾，不接受其他 panic 或断言失败。原始评分没有添加 COW 分值，Challenge 由额外专项验证。

关键调试记录：
- `badarg`/`exit` 曾因 `do_wait` 写 `code_store` 未开启 `SSTATUS_SUM` 触发内核 store page fault。修复：在 `do_wait` 及 `copy_to_user`/`copy_from_user` 中临时置位 `SSTATUS_SUM`。
- `divzero` 因 GCC 将 `1/zero` 优化为常量，未生成 `div` 指令。修复：改用内联汇编 `asm volatile("div %0, %1, %2")` 强制硬件除法。
- `forktest` 曾失败于 `init_main` 的 `nr_free_pages_store == nr_free_pages()` 断言，泄漏 3 页。根因是 SLOB 分配器从不归还完整空闲页给 PMM。修复：`slob_free` 在合并出页对齐、页大小的空闲块时（且由 `kfree` 触发），将其从链表摘下并调用 `__slob_free_pages` 归还。

## 六、实验总结与收获

### 对操作系统的理解

系统调用是受控的特权切换与服务分发，和普通 C 调用不同；本包用 a0 编号，与 SBI 的 a7 服务号也不同。Trap 帧连接寄存器 ABI 与内核语义，SPP 决定返回模式，sscratch 建立下一次陷入所需的栈条件。

用户地址空间隔离同时依赖页权限和内核的用户指针检查；只检查 syscall 编号并不够。测试中的实际权限故障证明硬件路径，而用户指针检查证明接口拒绝，两者不能互相代替。

完整用户进程生命周期涵盖创建（`fork`）、装载（`exec`）、运行（`yield`/`kill`）、退出（`exit`）与回收（`wait`）五个环节，缺一不可。`fork` 的独立复制、`exec` 的旧地址空间回收、`exit` 的僵尸与孤儿处理、`wait` 的睡眠唤醒，共同构成可复现的进程树管理。mm 引用计数与页引用计数分层管理地址空间，确保 `CLONE_VM` 共享与独立复制都能正确回收。

内核态访问用户内存必须显式开启 `SSTATUS_SUM`，否则即使页表项允许用户访问，S 模式仍会触发 store/load page fault。这一细节在 `do_wait`、`copy_to_user`、`copy_from_user` 中反复出现，说明权限检查不能仅停留在软件层面，必须配合硬件位。

SLOB 作为教学内核的简化分配器，虽然实现简洁，但不归还完整空闲页的缺陷会在高频 `kmalloc/kfree` 场景下造成物理内存泄漏。修复过程也说明：框架代码并不总是完全正确，需要结合实际测试（`forktest` 的内存断言）定位根因。

### AI 协作开发的经验

接口适配必须读当前包：extern/free_area、分配算法测试、用户库宽度等都可能与旧实验不同。用真实 U 态程序检查 ABI，比仅在内核构造一个帧调用 syscall 更有说服力。

接力开发时，A/B/C 的代码边界通过 `function1/2/3/4` 标记和交接说明明确划分，避免重复定义或覆盖。但接口契约（如 `kernel_execve` 对 Trap 帧位置的要求、`do_wait` 对 `code_store` 的检查归属）需要跨模块对齐，否则集成阶段会出现衔接错误。

调试内存泄漏时，从 `nr_free_pages()` 的宏观差异追踪到 SLOB 的微观行为，说明内核内存问题往往需要同时理解分配器策略和物理页管理。打印调试虽然原始，但在无 GDB 附加的条件下仍是有效手段；关键是选择对称的检查点（如 `init_main` 前后、`do_fork`/`do_exit` 前后）来缩小范围。
