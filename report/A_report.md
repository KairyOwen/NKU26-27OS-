# 操作系统实验报告

## 实验基本信息

| 项目 | 内容 |
|---|---|
| 实验名称 | Lab5：用户程序（A 阶段：基础适配、Trap 与系统调用） |
| 小组成员 | 2412101-张哲宇、2410683-刘梓涵、2411310-李镕吉 |
| A 阶段完成日期 | 2026-12-01 |
| 完整实验状态 | B/C 接力后由 C 合并最终报告、运行完整评分 |

### 小组分工

| 成员 | 负责练习/模块 |
|---|---|
| A 张哲宇 | 前置实验适配，双向 Trap 返回，模块一系统调用；协助最终联调并审核提交 |
| B 刘梓涵 | 模块二：首次用户进程、ELF/exec 装载与 wait |
| C 李镕吉 | 模块三 fork 复制、模块四退出控制；最终集成、测试及文档合并 |

按 A → B → C 接力，个人章节与提示词随代码交接。本文是 A 阶段报告，B/C 模块未实现，不把本阶段 PASS 记为完整 Lab5 通过。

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
| 刘梓涵 | 本人后续补充 | 本人后续补充 | B 阶段 |
| 李镕吉 | 本人后续补充 | 本人后续补充 | C 阶段 |

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

完整 Lab5 沿系统调用、首个用户程序、进程复制、进程退出四条线建立用户程序生命周期。用户侧把请求放入约定寄存器，经 ecall 进入内核；Trap 保存现场并把请求交给 syscall；do_* 实现真正的进程管理；返回结果写入 Trap 帧，经 sret 继续用户执行。

A 阶段建立这条链的入口与返回机制。B/C 再填入程序装载、真实复制、等待与资源回收语义。系统调用包装函数能把请求送到 do_fork，并不代表 do_fork 已正确复制进程。

### 2.2 功能的逐步实现

1. 按 Lab5 接口恢复物理页管理、映射维护、通用线程和调度基础，保留新增进程树字段及 B/C 标记。
2. 对照新版 SAVE_ALL 扩展 RESTORE_ALL，使返回 U/S 两种情况都满足 sscratch 和 sp 约定。
3. 实现用户 ecall 转接、分发表、sys_* 包装与错误返回，修正用户库的参数和宽度问题。
4. 临时构建一个最小 U 态程序，以接口替身验证 A 的实际 ABI、Trap 栈与权限边界；正式启动入口不被测试覆盖。
5. B 实现首次用户装载，C 实现复制和退出后，统一完成完整测试。A 的阶段不提前填写原评分分数。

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

原 kmalloc.c 仍有整数向指针参数转换的框架警告，不影响阶段运行；proc.c 中 B 尚未定义的静态函数产生预期警告，这不是完整 Lab5 已能链接的证明。

## 五、测试与验证

所有以下目标结果均在 2026-12-01 的 QEMU 4.1.1 中实测。阶段入口、最小用户镜像和 B/C 接口替身仅放在 tools 中，由脚本复制到 mktemp 副本，正式 init.c、Makefile 和原评分不变。

| 检查内容 | 实际结果与证据 |
|---|---|
| 原分配器、页表和内核别名访问 | check_alloc_page/check_pgdir/check_boot_pgdir succeeded |
| kmalloc、VMA | 原始初始化与自检 succeeded |
| S 态断点返回 | PASS，sscratch 仍为零 |
| 框架原始 test_lab5_syscall | [Test Syscall] PASS；原函数未改，在临时副本独立接入 |
| 真实 U 态执行与连续 ecall/sret | PASS，getpid 连续调用 32 次 |
| 参数与返回 | 覆盖 fork/wait/exec/kill/yield/putc/pgdir/exit 九个包装，接口替身核对参数与负返回值 |
| 非法编号与指针 | 0、空槽、全 1 编号返回 -E_INVAL；内核地址参数拒绝 |
| 用户栈和内核 Trap 帧 | 用户 sp 保持在低地址，陷入帧末端与保存的内核栈顶一致；用户栈保护值保持 |
| need_resched 检查点 | 测试调度替身被调用一次，未实际切换线程 |
| U 态非法读取内核页 | 实际 load page fault 进入退出处理入口，错误码正确 |
| 原完整 Lab5 评分、exec/fork/wait/exit 生命周期 | 未运行，待 B/C 完成 |

证据：logs/a-env.log、a-check-build.log、a-check-run.log、a-fault-build.log、a-fault-run.log，以及 foundation-build 和 a-static.log。

**测试边界：** fork 替身返回固定 PID，exec 替身返回错误，exit 替身负责阶段断言与 SBI 关机；这些都只存在于临时阶段入口。测试不能证明真实复制、装载、资源回收、调度切换或父子关系正确。用户非法读验证到 do_exit 入口，并未验证完整退出清理。测试没有启用定时器，timer 抢占需要 C 集成后再验。

基础调度/上下文文件已单独编译成目标文件；并未执行 B/C 首次用户启动链。用户已于 2026-12-01 在 Ubuntu 复现并提供四张真实截图，与归档日志对应。B 阶段未定义函数警告和原 kmalloc 警告均如实保留；末尾重复 PASS 为脚本 grep 汇总。

![A 阶段环境](./images/lab5_a_env.png)

![A 阶段编译与镜像生成](./images/lab5_a_build.png)

![真实用户态系统调用往返验证](./images/lab5_a_check.png)

![用户非法读取内核地址验证](./images/lab5_a_fault.png)

## 六、实验总结与收获

### 对操作系统的理解

系统调用是受控的特权切换与服务分发，和普通 C 调用不同；本包用 a0 编号，与 SBI 的 a7 服务号也不同。Trap 帧连接寄存器 ABI 与内核语义，SPP 决定返回模式，sscratch 建立下一次陷入所需的栈条件。

用户地址空间隔离同时依赖页权限和内核的用户指针检查；只检查 syscall 编号并不够。阶段测试中的实际权限故障证明硬件路径，而用户指针检查证明接口拒绝，两者不能互相代替。

重要但本阶段没有实现的内容包括完整 ELF 装载、普通 fork 复制、共享 mm 生命周期、僵尸回收与等待；这些由 B/C 在本实验完成。COW、页面置换、文件系统 exec 加载、多核同步和更完善的安全策略也不能仅凭当前 ecall 往返宣称实现。

### AI 协作开发的经验

接口适配必须读当前包：extern/free_area、分配算法测试、用户库宽度等都可能与旧实验不同。用真实 U 态程序检查 ABI，比仅在内核构造一个帧调用 syscall 更有说服力；但通过接口替身只能证明调用链，要在报告中写清替身和生命周期实现的界限。
