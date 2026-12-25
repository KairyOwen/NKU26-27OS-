# Lab 6 进程调度 · 模块一

张哲宇 2412101 ｜ A 阶段

## 从进程表扫描到调度类

实验五的 schedule 沿 proc_list 从当前进程往后找可运行进程。这个链表还负责记录睡眠等状态的进程。查看本组 Lab5 的 sched.h 可以看到，当时没有独立的 struct run_queue。实验六保留进程表，新增只组织候选进程的运行队列。当前正在执行的进程通常不在队里，所以调度前要检查它是否仍可运行，再决定是否放回队列。

我从小组 Lab5 必做版 6ef73c6 迁移物理页管理、页表和用户地址空间、进程创建与退出、上下文切换、陷阱及系统调用代码。沿用普通 fork 深复制，未带入选做 COW。保留 Lab6 的 gettime 和设置优先级接口，默认用户程序选 priority。框架接好后，B 可以先实现轮转，C 再比较加权调度。

## 接口契约与初始化

kern_init 依次完成控制台、设备树、物理内存、中断控制器、异常入口和虚拟内存初始化，随后调用 sched_init、proc_init、clock_init 和 intr_enable，最后进入 cpu_idle。调度类先于第一个线程就绪，保证创建 initproc 时唤醒路径已有可用队列。

sched_init 初始化 timer_list，将 sched_class 指向 &default_sched_class，让 rq 指向静态对象 __rq，设 max_time_slice 为 5，调用类的 init 并打印名称。run_list 是 RR 双向链表的哨兵，lab6_run_pool 是 Stride 斜堆的根。两种容器共用 proc_num 和时间片上限。当前绑定的策略维护自己的容器，同一个候选进程无需同时进入两者。

|回调|调用时机与责任|
|---|---|
|init|启动时建立空容器，清零计数，保留时间片上限|
|enqueue|进程被唤醒或仍可运行的 current 重新参选时加入，维护 rq、节点、计数和时间片|
|pick_next|选择候选者，空队列返回 NULL。Stride 在此更新选中者的累计值|
|dequeue|框架选定后移除一次，避免运行中的进程仍留在队内|
|proc_tick|每个普通进程的时钟节拍更新剩余时间片，耗尽时请求重新调度|

函数指针把上述五个调用点固定下来。新增策略时实现同一组函数，定义并声明调度类对象，确保源文件参与构建，在 sched_init 改绑到对应对象即可。切换至 stride_sched_class 时保留 default_sched_class 供测试使用。若运行中切换还需迁移已有队列，本实验采用启动时选择。

## 新进程与时钟

alloc_proc 保留已有初始化，令 rq 为 NULL，run_link 自环，斜堆节点父、左、右指针为空。time_slice 和 lab6_stride 从 0 开始，首次入队由策略补足时间片。lab6_priority 初值 1，避免未设置权重时除零。分配 PCB 时状态仍是 PROC_UNINIT，提前入队可能让调度器选中尚无有效执行上下文的进程。

wakeup_proc 在本地关中断区间排除僵尸，把非就绪进程转为 PROC_RUNNABLE 并清 wait_state，仅对非当前进程调用入队包装函数。重复唤醒只警告。包装函数跳过 idleproc，普通进程全部阻塞时才用它兜底。

IRQ_S_TIMER 先安排下一次事件，再递增 ticks，有 current 时每次都转发。若沿用 Lab5 每 100 次才设置标记的逻辑，调度类无法逐拍消耗时间片。idle 的节拍由包装函数直接置位。need_resched 表示待处理的请求，返回用户态前先检查退出标志，再决定是否调度。内核态中断返回不会无条件切换，idle 在自己的循环里检查请求。

~~~mermaid
flowchart TD
 T[时钟中断] --> N[安排下一事件并递增 ticks]
 N --> V{current 有效?}
 V -- 否 --> Z[返回]
 V -- 是 --> H[sched_class_proc_tick]
 H --> I{idle?}
 I -- 是 --> A[设置 need_resched]
 I -- 否 --> P[proc_tick 更新剩余时间片]
 P --> Q{时间片耗尽?}
 Q -- 是 --> A
 Q -- 否 --> R[检查已有调度请求]
 A --> R
 R --> F{返回用户态且未退出或进入 idle 循环 已请求调度?}
 F -- 否 --> Z
 F -- 是 --> S[schedule 保存并关闭本地中断 清标志]
 S --> C{当前仍可运行且非 idle?}
 C -- 是 --> E[enqueue]
 C -- 否 --> K[pick_next]
 E --> K
 K --> D{有候选?}
 D -- 是 --> U[dequeue]
 D -- 否 --> B[选择 idleproc]
 U --> L[增加 runs]
 B --> L
 L --> X{目标不同?}
 X -- 是 --> Y[proc_run 切换页表和上下文]
 X -- 否 --> W[恢复原中断状态]
 Y --> W
~~~

主动 yield 也会设置请求。等待和退出可直接进入 schedule，睡眠或僵尸进程不会重新入队。即使只剩当前进程，也要完成入队、选择、出队和 runs 计数，只有上下文切换可以跳过。

## 调试和实测

第一次编译中，current 和 PF_EXITING 未声明，do_pgfault 出现隐式声明。Lab5 的头文件依赖不能照搬到新的 sched.h。我在 trap.c 显式包含 proc.h，并在 vmm.h 补上与实现一致的原型。另将 kmalloc.c 中传给 kva2page 的整数地址显式转为指针。构建日志中 testbss 的越界警告来自课程故意设置的越界写测试，保留原测试。

在 code 目录运行 bash tools/validate_a.sh。脚本把代码复制到临时目录，使用 A_probe 调度类检查首次入队的六个字段、运行队列归属与计数，并在收到第五个普通进程节拍时输出标记。探针每拍请求调度，以便在两种正式算法尚未接入时检验框架。

本次 QEMU 4.1.1 启动 priority，PCB initial state 和 timer dispatch 均通过。五个子进程结束，父进程完成等待，空闲页恢复到 31566，内核分配量回到 0。控制台字符有交错，可查看父进程汇总行。随后 init_main 返回，框架禁止 initproc 退出，触发预期的 initproc exit.。脚本同时检查内存通过标志及唯一的预期 panic。探针结果 1 1 1 1 1 只说明此次运行负载接近，不能证明正式 RR 或 Stride 正确。

### 图 1　调度器初始化与时钟转发

![A_probe 检查 PCB 初值及连续时钟节拍](images/01-framework-init.png)

### 图 2　五个子进程结束后的资源回收

![父进程完成等待，空闲页和内核分配量恢复](images/02-framework-result.png)

父进程汇总的五组 acc 在 1080000 到 1108000 之间。探针不按权重分配处理器时间，因而这组数据仅用于后续对照。

[构建日志](logs/a-build.log) · [运行日志](logs/a-run.log) · [规格与提示词](prompt.md)

## 与 OS 原理的联系

- 调度机制与策略分离在这里体现为 schedule 维护状态和切换顺序，调度类决定谁先执行。RR 以队列顺序分配机会，Stride 以累计进度表达权重。
- 可运行与运行在原理中常分成两个状态。这里二者共用 PROC_RUNNABLE，由 current 和队列成员关系区分。
- 抢占依赖定时器，也依赖安全切换点。时间片耗尽和真正换进程可能发生在不同位置。
- 单核关本地中断保护队列操作。多核的跨核同步、CPU 亲和性、负载均衡，以及实时调度的截止期保证均未在本模块实现。

## 集成边界

正式 function2 和 function3 留给 B、C。课程注入脚本同时测试两个类，完整评分和两种算法的对照实验应在集成后追加。
# Lab 6 进程调度 · 模块二 Round-Robin

刘梓涵 2410683 ｜ B 阶段 ｜ 基线 `06273a9`

## 一次轮转怎样发生

[RR 实现](../code/kern/schedule/default_sched.c) 将五个接口注册为 `RR_scheduler`。假设 P3 正在运行，P4、P5 依次等待。P3 用完时间片仍可运行时，框架把它放到队尾，队列变为 [P4, P5, P3]。选择 P4 后，队列仍有三个节点。只有 `schedule` 调用出队接口后，队列才变为 [P5, P3]。如果 P3 已阻塞，它要等唤醒才能重新入队。

|接口|操作与约束|
|---|---|
|`RR_init`|将哨兵初始化为自环、计数清零、上限设为 `MAX_TIME_SLICE`。课程测试从全零队列开始，不能依赖框架预先赋值。|
|`RR_enqueue`|断言节点为自环，再用 `list_add_before` 插到哨兵之前，记录所属队列并加一。仅当剩余片非正或超过队列上限时补满。|
|`RR_pick_next`|空队列返回 NULL，否则用 `le2proc` 从首节点取 PCB。重复查询不改变顺序或计数。|
|`RR_dequeue`|检查归属、链接和计数，用 `list_del_init` 摘除并恢复自环，清空 rq，计数减一。|
|`RR_proc_tick`|正数减一，到零置 `need_resched`，额外 tick 不会减成负数。切换时机由框架决定。|

## 对照本组 Lab5 同名函数

|函数|Lab5（6ef73c6）|Lab6|
|---|---|---|
|`wakeup_proc`|恢复可运行状态，清等待标记。|还需将新唤醒的非当前进程入队。包装函数过滤 idle。|
|`schedule`|从当前节点之后扫描进程表，最坏检查全部进程。|当前进程仍可运行时回队，选取并摘除队首，无候选时回退到 idle。选中自身也要出队，可省去切换。|
|`interrupt_handler`|按全局 ticks 的 100 倍数请求调度。|每个时钟事件转发给调度框架，RR 按进程扣减剩余时间。|

## 验证与实际问题

本机 WSL 的默认 QEMU 7.0.0 使用原启动命令时停在 OpenSBI。指定已有的 QEMU 4.1.1 后，原 Makefile 可直接运行。构建中 `user/testbss.c` 有数组越界警告，RR 文件无告警。以下命令从仓库根目录执行，脚本在临时副本中构建，重跑会更新四份 B 日志。

```bash
export QEMU="$HOME/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64"
bash code/tools/validate_b.sh
```

**正式版本。** 默认 `make qemu` 执行 priority。下表使用父进程 waitpid 后的汇总时间，单位为毫秒，表示读取结果时的系统时间。acc 为子进程的循环计数。

|PID|设置的优先级|acc|父进程记录时间（ms）|
|---:|---:|---:|---:|
|3|1|760000|2010|
|4|2|764000|2010|
|5|3|776000|2010|
|6|4|788000|2020|
|7|5|732000|2020|

RR 不读取权重。最大与最小计数之比约 1.08，按首项归一化并取整得到 `1 1 1 1 1`，说明本次负载下各进程工作量接近。五个子进程均已回收，空闲页恢复至 31563，内核分配量归零。内存检查通过后，init_main 返回触发 do_exit 对 initproc 的退出保护，日志末尾保留了该 panic。

![正式 RR 运行 priority 与内存检查](images/b-run.png)

**独立验证。** [验证脚本](../code/tools/validate_b.sh) 在临时副本中调用课程原有的 RR 测试，再用上限 3 和两个模拟 PCB 验证空队列、尾插、连续两次查看队首、出队自环、重新入队保留 2 ticks、超限重置、计数归零及到期后额外 tick。实际调度中，在出队后记录前十次子进程选择，得到两轮 3 → 4 → 5 → 6 → 7，每次剩余 5 ticks，另有 4 个进程等待。打印会影响计时，故上表采用无追踪版本。

![课程 RR 测试、边界断言与两轮实际调度](images/b-trace.png)

**重复入队负例。** 第三次启动故意把同一节点连续入队两次，第二次在修改链表前触发 `list_empty(&proc->run_link)` 断言。此轮预期提前终止，与前两轮结束时的 initproc 退出保护分开判断。

[构建](logs/b-build.log) · [正式运行](logs/b-run.log) · [轮转追踪](logs/b-trace.log) · [重复入队](logs/b-duplicate.log) · [AI 提示词](prompt.md)

## 时间片和扩展

RR 的链表操作均为 O(1)。在单核、固定 n 个持续就绪进程且每次用满时间片的条件下，忽略切换开销，一个进程从片尾到再次运行约等待 (n−1)q。按本实验约 100 Hz、q 为 5 ticks 估算，每片约 50 ms，五个进程需等约 200 ms。缩短时间片能降低等待，但会增加切换和缓存重建开销。时间片过长时短任务可能长时间排在计算密集型任务之后。当前保留课程默认值，未做最优值测量。RR 无法按不同重要性分配 CPU 份额。

若要扩展，提示词需要给出可检验的策略与并发条件，具体可写为以下两项。

- **优先级 RR**。请实现每个优先级一个 FIFO，优先选最高非空队列，同级轮转。规定高优先级唤醒时请求抢占，被抢占者保留余片。加入等待老化，测试同级公平、跨级抢占、动态改级后无重复节点及低优先级最终获调度。
- **多核 RR**。请将 current、idle 和运行队列按 CPU 分开，用队列锁保护跨核访问，迁移时按 CPU 编号顺序加锁。定义亲和性、空闲核拉取和跨核唤醒通知，压力测试并发唤醒与迁移，核对进程不会同时在两核运行、队列计数与成员一致。

## 交给 C

当前绑定保留 `default_sched_class`。以上脚本适用于 B 阶段的 RR 绑定。C 实现 Stride 后请保留 RR，切换绑定并在相同环境重跑 priority，追加两种策略的对照和完整 `make grade` 输出。此处仅验证 RR。

# Lab 6 进程调度 · 模块三 Stride

李镕吉 2411310 ｜ C 阶段 ｜ 集成修复后复测（默认绑定 `stride_scheduler`）

> 集成说明：C 初次推送时远端分支意外变成了无共同祖先的孤立历史，仅剩 5 个文件，丢失了 `Makefile`、RR 实现、构建系统、截图日志，并改动了 `code/tools/grade.sh`。本次通过 `git merge --allow-unrelated-histories` 将远端提交合回 A+B 完整基线（未强推、保留双方提交记录），恢复全部缺失文件与官方原版评分脚本（`grade.sh`、`inject.py`、`test_lab6.c` 均与官方版本一致），保留 C 的斜堆 Stride 主体实现，同时修复了下面说明的回绕比较器与学号标注问题。`code/` 目录对应课程的 `labcodes/lab6`。

## 斜堆与比较器

[Stride 实现](../code/kern/schedule/default_sched_stride.c) 使用课程提供的斜堆组织就绪进程，文件以 `//lab6 function3 2411310` 标注学号。斜堆是支持合并的优先队列，摊还时间复杂度为 O(log n)。五个接口通过 `skew_heap_insert`、`skew_heap_remove` 操作 `lab6_run_pool` 节点，由比较器决定堆序。类名严格写为 `stride_scheduler`，与课程 `tools/test_lab6.c` 的要求一致。

`proc_stride_comp_f` 以 `lab6_stride` 为键，返回值为规范的 `-1`、`0`、`1`。这里必须返回精确值而不是任意负数：课程 `skew_heap.h` 的 `skew_heap_merge` 用 `if (comp(a, b) == -1)` 判断方向，若返回其他负值会被当作右分支处理。

| 接口 | 操作与约束 |
|---|---|
| `stride_init` | 清空斜堆根指针 `lab6_run_pool`、计数归零，并将 `max_time_slice` 设为 `MAX_TIME_SLICE`（与 RR 一致，避免清零队列初始化后余片被重置为 0）。 |
| `stride_enqueue` | 断言该进程不在当前队列（`proc->rq != rq`，防止重复插入破坏斜堆链接）；余片非正或超上限时重置为 `max_time_slice`；用 `skew_heap_insert` 插入并更新归属和计数。 |
| `stride_pick_next` | 空堆返回 NULL，只查看不摘除；取根节点对应 PCB，按 `BIG_STRIDE / priority` 增加 stride（`uint32_t` 自然回绕），零权重回退为 1 避免除零。 |
| `stride_dequeue` | 断言计数与队列归属合法，用 `skew_heap_remove` 摘除，调用 `skew_heap_init` 清理节点指针，清空 `rq` 并将计数减一。 |
| `stride_proc_tick` | 剩余片为正数时减一，到零只置 `need_resched`，实际切换由框架统一完成。 |

## 权重比例与最大差界

记进程 i 的权重为 `w_i`，步长 `s_i = BIG_STRIDE / w_i`，最大步长 `s_max = BIG_STRIDE / min_priority`。设任意时刻就绪进程的最小、最大 stride 为 `m`、`M`，可以归纳证明不变量 `M − m ≤ s_max`：

- **基例**：初始所有进程 stride 均为 0，`M − m = 0 ≤ s_max`。
- **归纳步**：设选取前 `M − m ≤ s_max`。`pick_next` 选中堆顶进程 p，其 stride 必为当前最小值 `m`，增加步长 `s_p ≤ s_max` 后，`stride_p_new = m + s_p` 落在区间 `[m, m + s_max]` 内。其余进程 stride 均不小于 `m` 且不大于 `M`，而由归纳假设 `M ≤ m + s_max`，因此选取并更新后全局最大 stride 不超过 `m + s_max`、最小 stride 不小于 `m`，新差值仍不超过 `s_max`。

（注：C 初稿归纳中“p 增加后至多等于原第二大值”的表述不严谨，p 的步长较大时可能越过其他进程；但只要上界仍由 `m + s_max` 控制，差界结论依然成立。）

长期运行下，每次选中按 `1 / w` 推进进度，权重高的进程被更频繁地选中，稳态 CPU 时间份额与 priority 成正比；最大步长上界则保证任意两进程的进度差不会无限拉大。以上结论的成立条件包括：进程持续处于就绪状态、每次选中都能获得完整时间片、优先级在运行期不频繁突变。若进程中途睡眠或被动态改权，其已有 stride 不会自动补偿历史欠账，重新入队后需要一段时间重新收敛。

## 32 位回绕与 BIG_STRIDE

`proc.h` 中 `lab6_stride` 的类型是 `uint32_t`。C 初稿比较器直接比较 `p->lab6_stride < q->lab6_stride`（无符号比较），回绕后新的小数值会被误判为最小进度，导致部分进程被反复选中；C 初稿报告虽声称已按有符号语义比较，代码却并未转换，报告与代码不一致。本次已改为：

```c
int32_t diff = (int32_t)(p->lab6_stride - q->lab6_stride);
return (diff > 0) - (diff < 0);
```

原理：C 语言中两个 `uint32_t` 相减按模 2^32 精确定义（无符号溢出属于定义行为，不是未定义行为），得到回绕后的 32 位位模式；再强制转换为 `int32_t` 后按二补码解释。只要任意两进程的真实 stride 差满足 `|Δ| < 2^31`，这个有符号差值就与未回绕时的真实差完全相等。由上面的差界证明，`Δ ≤ BIG_STRIDE / min_priority ≤ BIG_STRIDE = 0x7FFFFFFF = 2^31 − 1 < 2^31`，因此回绕比较严格安全。

`BIG_STRIDE` 取 `0x7FFFFFFF`（`INT32_MAX`）的选取依据：1）它是 `int32_t` 正半区最大值，天然满足最大步长小于半周期 `2^31` 的回绕安全条件；2）对常见的小整数权重（如 1～5）做整数除法 `BIG_STRIDE / priority` 时商依然很大，除法截断误差极小，且步长本身不会为 0。若把 `BIG_STRIDE` 取得过大（如超过 `2^31`），最大步长可能超过或等于半周期，单差值比较就会出现歧义。

## 绑定与官方评分

`code/kern/schedule/sched.c` 的 `sched_init` 中 `sched_class` 指向 `&stride_sched_class`，RR 的 `default_sched_class` 和全部五个接口完整保留在 `default_sched.c` 中，课程注入脚本 `tools/inject.py` 会在 `sched_init` 末尾直接调用 `test_lab6_rr_scheduler()` 和 `test_lab6_stride_scheduler()`，因此两套类都会被测试。

`code/tools/grade.sh` 已恢复官方原版，未做本地兼容修改。官方脚本默认 `brkfun=readline`：内核跑完 `priority` 并打印 `init check memory pass.` 后，`init_main` 返回触发 `do_exit` 的 `panic("initproc exit.")`，进入 `kmonitor` 调用 `readline("K> ")`，GDB 断点随即命中并由脚本主动结束 QEMU、检查串口日志。此前 C 在脚本中删去 `brkfun` 并加 `sleep 8; kill` 属于非必要改动，恢复原版后验证一次通过。

本机 WSL 中默认的 QEMU 7.0.0 在 `-device loader,file=bin/ucore.img,addr=0x80200000` 参数下会停在 OpenSBI，因此沿用本机已有的 QEMU 4.1.1 实测。在 `code/` 目录执行（日志全文见 [c-grade.log](logs/c-grade.log)）：

```bash
export QEMU=$HOME/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64
make grade QEMU=$QEMU
```

```text
lab6 injection complete
priority:                (3.1s)
  -check result:                               -RR Scheduler:                             OK
  -Stride Scheduler:                         OK
OK
  -check output:                             OK
Total Score: 60/60
```

命令退出码为 0。`RR Scheduler`、`Stride Scheduler`、串口输出检查和 `check output` 全部 OK。

![官方原版 make grade 实际输出：60/60](images/c-grade.png)

## 两种策略对照

两组实验均在同一台机器的 WSL、同一 QEMU 4.1.1 下运行默认 `priority` 程序（权重 1～5，按 `gettime_msec() > 2000` 停止）。

**RR（同环境复测对照，默认绑定临时切回 `default_sched_class` 的临时副本）**

| PID | priority | acc | 相对 P3 比值 | 父进程记录时间（ms） |
|---:|---:|---:|---:|---:|
| 3 | 1 | 804000 | 1.00 | 2020 |
| 4 | 2 | 812000 | 1.01 | 2020 |
| 5 | 3 | 796000 | 0.99 | 2020 |
| 6 | 4 | 788000 | 0.98 | 2020 |
| 7 | 5 | 812000 | 1.01 | 2020 |

`sched result: 1 1 1 1 1`，RR 完全按队列轮转，不读取权重，五个进程 `acc` 基本相等。

**Stride（正式提交版本，`sched_init` 默认绑定 `stride_scheduler`）**

| PID | priority | acc | 相对 P3 比值 | 理论稳态比值 | 实测份额 | 理论份额 |
|---:|---:|---:|---:|---:|---:|---:|
| 3 | 1 | 384000 | 1.00 | 1 | 9.57% | 6.67% |
| 4 | 2 | 612000 | 1.59 | 2 | 15.25% | 13.33% |
| 5 | 3 | 832000 | 2.17 | 3 | 20.74% | 20.00% |
| 6 | 4 | 1004000 | 2.61 | 4 | 25.03% | 26.67% |
| 7 | 5 | 1180000 | 3.07 | 5 | 29.41% | 33.33% |

`sched result: 1 2 2 3 3`，`main: wait pids over`、`init check memory pass.` 均正常出现（完整日志见 [c-run.log](logs/c-run.log)，同环境 RR 对照日志见 [c-rr-compare.log](logs/c-rr-compare.log)）。连续重跑 3 次 Stride，`acc` 比例稳定在 `1 : 1.5～1.6 : 2.05～2.17 : 2.5～2.6 : 3.03～3.12` 区间，高优先级进程稳定获得更多 CPU 时间，不再出现 C 初稿中 PID 6 占比畸高（11.58 倍）的异常。

**为什么实测比例约为 `1 : 1.59 : 2.17 : 2.61 : 3.07` 而不是精确的 `1 : 2 : 3 : 4 : 5`？**

1. **测试窗口内的离散时间片次数很少**：`priority.c` 按墙钟时间 `gettime_msec() > 2000` 让子进程退出，而时钟中断为 100 Hz（`timebase = 100000`），`MAX_TIME_SLICE = 5`（每片约 50 ms）。2000 ms 内满时间片总数上限仅约 40 个，扣除启动与陆续退出阶段后实际跨进程轮换只有二三十次，样本量远小于稳态收敛所需的选取次数；初始全部进程 `lab6_stride = 0` 的起始暂态和小权重进程每次 ±1 个时间片的量化误差在短窗口内占比很大。
2. **斜堆选取序列的精确模拟验证**：用与 `skew_heap.h` 及修复后比较器完全相同的逻辑做离线模拟（初始 stride 全 0，权重 1～5），前 20 次选取各进程次数恰为 `2 : 3 : 4 : 5 : 6`（归一化即 `1 : 1.5 : 2 : 2.5 : 3`），第 40 次为 `3 : 5 : 8 : 11 : 13`，第 100 次为 `7 : 13 : 20 : 27 : 33`（归一化 `1 : 1.86 : 2.86 : 3.86 : 4.71`），继续模拟到 100000 次时比值精确收敛到 `1 : 2 : 3 : 4 : 5`。模拟第 20 次的结果与本实验实测比例高度吻合，说明偏差来自短窗口离散效应而非比较器错误。
3. **总工作量守恒**：三次 Stride 运行的五进程 `acc` 之和约为 4012k，与 RR 对照运行的总和 4012k 相同，说明修复后所有 CPU 计算份额都被公平地分配给了这五个进程，没有空转浪费。此外，五个子进程退出后内存回收正常（`nr_free` 回到预期值，`kallocated=0`），随后出现的 `initproc exit.` 是框架对 `initproc` 退出的固定保护性 panic，与 RR 阶段一致。
4. **长窗口实测直接收敛到 `1 2 3 4 5`**：为进一步验证这不是代码缺陷，我们在临时副本中仅把 `priority.c` 的 `MAX_TIME` 从 2000 改为 10000（内核代码完全不动），其他条件不变运行一次，得到下表实测数据，程序自身输出的 `sched result` 精确等于 `1 2 3 4 5`（完整日志见 [c-stride-10s.log](logs/c-stride-10s.log)）：

| PID | priority | 10 秒窗口实测 acc | 相对 P3 比值 | 2 秒窗口实测比值 |
|---:|---:|---:|---:|---:|
| 3 | 1 | 1384000 | 1.00 | 1.00 |
| 4 | 2 | 2592000 | 1.87 | 1.59 |
| 5 | 3 | 3976000 | 2.87 | 2.17 |
| 6 | 4 | 5136000 | 3.71 | 2.61 |
| 7 | 5 | 6544000 | 4.73 | 3.07 |

窗口拉长后权重比值明显向 `1 : 2 : 3 : 4 : 5` 收敛，`sched result` 直接命中理论值，证明 2 秒下的 `1 2 2 3 3` 纯粹来自官方测试程序的短窗口量化效应，调度算法本身按权重正确分配 CPU 时间。

![正式 Stride 运行 priority 与内存检查](images/c-run.png)

[构建日志](logs/c-build.log) · [Stride 运行日志](logs/c-run.log) · [同环境 RR 对照日志](logs/c-rr-compare.log) · [10 秒长窗口收敛日志](logs/c-stride-10s.log) · [官方 make grade 日志](logs/c-grade.log) · [AI 提示词](prompt.md)


---

# 官方实验要求对照补充（最终集成提交说明）

本节按实验指导书 `lab6_2_1_exercises`（练习与报告问题）和 `lab6_5_labs_requirement`（实验报告要求）逐项对照补齐，前文 A、B、C 各模块原有文字保持完整；C 模块正文中的比较器已同步命名为指导书要求的 `proc_stride_comp_f`。

## 一、实验整体逻辑与实现顺序（lab6_5 第 1 条）

本实验围绕“先搭通用调度框架，再实现策略，最后替换默认策略并对比”的主线推进：

1. **模块一（框架准备）**：补回 Lab2–5 的内存、页表、进程与系统调用基础代码；扩展 PCB 的六个调度字段（`rq`、`run_link`、`time_slice`、`lab6_run_pool`、`lab6_stride`、`lab6_priority`）并在 `alloc_proc` 初始化；改造 `interrupt_handler` 让每次时钟中断把节拍交给 `sched_class_proc_tick`；补齐通用 `schedule()`，用 `struct sched_class` 的函数指针把“何时调度”与“调度谁”分离。
2. **模块二（RR 策略）**：在 `default_sched.c` 用双向链表哨兵 `run_list` 实现 `RR_scheduler` 五个接口并定义 `default_sched_class`，`sched_init` 初始绑定它，验证队尾入队、队首选择、空队列、时间片扣减与 `need_resched`。
3. **模块三（Stride 策略与集成）**：在 `default_sched_stride.c` 用斜堆 `lab6_run_pool` 实现 `stride_scheduler` 五个接口（`proc_stride_comp_f` 处理 `uint32_t` 回绕、零权重保护、`BIG_STRIDE` 步长推进）并定义 `stride_sched_class`；保留 RR 不动，在 `sched_init` 将默认绑定切换为 `stride_sched_class`，最后用课程注入脚本 `make grade` 同时检验两套调度类，并用 `priority` 对照两种策略。

## 二、功能模块一任务三：调度框架理解六问速查（练习模块一理解题）

前文模块一已给出完整论述与 Mermaid 流程图，这里按题目六问逐条给出直接答案方便查阅：

1. **调度类结构体（`struct sched_class`）**：`init(rq)` 在 `sched_init` 启动时建立空队列并设默认余片；`enqueue(rq, proc)` 在进程被唤醒（`wakeup_proc`）或 `schedule()` 中仍可运行的 `current` 重新参选时入队；`pick_next(rq)` 在 `schedule()` 中选下一个候选（空队列返回 NULL，Stride 在此累加 stride）；`dequeue(rq, proc)` 在框架选定后把候选从队列摘除一次；`proc_tick(rq, proc)` 在每次时钟中断时扣减 `time_slice` 并在耗尽时置 `need_resched`。用函数指针而非固定函数调用，是为了让框架只依赖抽象接口，替换 RR/Stride 只改 `sched_class` 指向而不修改 `schedule`、中断等通用代码，实现机制与策略解耦。
2. **运行队列（`struct run_queue`）**：Lab5 没有独立的 `struct run_queue` 类型（`run_queue` 仅是概念，可运行进程混在全局 `proc_list` 中由 `schedule` 线性扫描）；Lab6 定义了独立 `run_queue`，同时包含 `run_list`（双向链表，供 RR O(1) 尾插取首）和 `lab6_run_pool`（斜堆节点指针，供 Stride O(log n) 选最小 stride），外加共用字段 `proc_num` 和 `max_time_slice`。两种容器并存是因为框架用同一个 `run_queue` 类型承载不同策略的内部数据结构，当前激活的策略只维护自己的那一种容器。
3. **框架函数（`sched_init` / `wakeup_proc` / `schedule`）**：`sched_init` 不再写死某种算法逻辑，只负责 `sched_class` 指向具体类并调用其 `init`；`wakeup_proc` 负责状态迁移到 `PROC_RUNNABLE` 并调用入队包装（跳过 `idleproc`）；`schedule` 统一执行“关本地中断 → 保存并清 `need_resched` → 若 `current` 可运行则入队 → `pick_next` → 非空则 `dequeue`，空则回退 `idleproc` → `runs++` → `next != current` 才 `proc_run` → 恢复中断状态”。它们全程只调用 `sched_class->...`，不感知 RR 链表或 Stride 斜堆细节。
4. **调度类初始化流程**：`entry.S` 建立初始栈并进入 `kern_init` → 依次完成串口/设备树/物理内存管理/中断/异常入口/虚拟内存初始化 → 调用 `sched_init()`（此时将 `sched_class` 绑定到 `stride_sched_class`，`rq` 指向静态 `__rq`，`max_time_slice = MAX_TIME_SLICE` 并调用 `stride_init`；若绑 RR 则为 `&default_sched_class`）→ `proc_init` 创建 `idleproc` 与 `initproc` 并入队 → `clock_init` 与 `intr_enable` 开启时钟 → 进入 `cpu_idle` 循环触发首次 `schedule`。
5. **进程调度流程与 `need_resched`**：完整流程图见模块一 Mermaid 图。要点：时钟中断 `IRQ_S_TIMER` 先 `clock_set_next_event()` 再 `ticks++`，`current` 有效时调用 `sched_class_proc_tick(current)`；非 idle 进程扣余片，减到 0 才置 `need_resched=1`（idle 由包装函数直接置位）；`need_resched` 是“请求重新调度”的延迟标记而非立即切换开关——中断处理函数不直接切进程，而是在返回用户态前或 `cpu_idle` 循环检查该标记并调用 `schedule()`，保证只在安全上下文切换点换进程。
6. **添加/切换新算法需要改什么、为何方便**：新写一个调度类文件实现五个接口与 `struct sched_class` 对象，在 `default_sched.h` 声明外部符号，并在 `sched_init` 中把 `sched_class` 指针改为新类（或在代码中做条件选择）。由于 Makefile 按 `kern/schedule` 自动编译源文件，且框架接口不变，增删或切换算法无需改动 `trap.c`、`wakeup_proc` 或 `schedule` 主体。本实验按题目 Tips 要求，默认绑定切为 `stride_sched_class`，同时保留 `default_sched_class` 供课程脚本测试。

## 三、功能模块二（RR）报告要求对照补充

- **完整 prompt**：见 [prompt.md](prompt.md) 中“function2 规格与复现提示词”（含原始任务提示词与复现规格）。
- **Lab5 与 Lab6 同名函数比较及不修改的后果**：前文已对比 `wakeup_proc`、`schedule`、`interrupt_handler`。若 `interrupt_handler` 不改：Lab5 每 100 ticks 才置一次 `need_resched`，而 Lab6 `MAX_TIME_SLICE = 5`，进程会一直占着 CPU 跑满 100 ticks 才换，RR 退化为大块时间片、Stride 余片机制失效；若 `wakeup_proc` 不把新唤醒进程入队：它状态虽为 `PROC_RUNNABLE` 却不在运行队列里，`pick_next` 永远看不到它，导致进程假死。
- **边界情况与链表/idle 处理汇总**：空队列时 `RR_pick_next` 返回 NULL；重复入队在修改链表前被 `assert(list_empty(&proc->run_link))` 拦截；`time_slice <= 0` 或超过 `max_time_slice` 时重置为上限；出队断言归属与计数后用 `list_del_init` 恢复节点自环、清 `rq`、减 `proc_num`；`idleproc` 由框架包装函数排除在入队和 `proc_tick` 之外，仅作为空队列兜底，且若 `schedule` 选中 `current` 自身则跳过 `proc_run` 直接恢复中断返回。
- **RR 优缺点与时间片影响总结**：优点是实现简单、入队/出队/选首均为 O(1)、就绪队列顺序确定且无饥饿、各进程机会均等；缺点是不区分进程重要性或交互优先级（CPU 密集与 IO 敏感进程一视同仁）、上下文切换频繁时开销占比上升。时间片过小会放大切换与地址空间/缓存切换成本，过大则接近 FCFS、增加交互等待延迟；本实验沿用框架 `MAX_TIME_SLICE = 5`（100 Hz 下约 50 ms）。
- **`make grade` 输出展示说明**：B 阶段按小组分工先验证 RR（`make qemu` 与 RR 专项测试截图见模块二），C 完成 Stride 并切换绑定后统一运行了完整 `make grade`；其真实输出（含 `RR Scheduler OK`、`Stride Scheduler OK`、`Total Score: 60/60`）和截图见模块三“绑定与官方评分”及 [c-grade.log](logs/c-grade.log)。

## 四、功能模块三（Stride）prompt 与 AI 生成结果分析

- **完整 prompt**：见 [prompt.md](prompt.md) 中“Lab6 C 阶段规格与提示词 · 李镕吉 2411310”及末尾“集成修复与合并复现提示词”。
- **prompt 对四项要素的描述与 AI 结果核验**：
  - 调度规则：prompt 写明每次选 `lab6_stride` 最小者、`pick_next` 中 `stride += BIG_STRIDE / priority`、零权重回退 1。AI 初稿在调度规则、余片扣减和 `priority == 0` 保护上满足要求。
  - 数据结构：prompt 指定使用 `lab6_run_pool` 斜堆、`skew_heap_insert`/`skew_heap_remove` 和 `stride_scheduler` 类名。AI 初稿正确使用了斜堆接口与类名，通过单元测试。
  - 溢出处理：C 初稿 prompt 写的是“说明 32 位无符号回绕为何安全及 `BIG_STRIDE` 选取依据”——把重点写成了**文字论证**，却没有强制规定比较器必须返回 `int32_t` 差值。**结果 AI 在文字上声称“按有符号语义比较”，代码却写成了 `p->lab6_stride < q->lab6_stride` 无符号直接比较**，不满足溢出处理要求。修复时的 prompt 直接给出强制代码形式（`int32_t diff = (int32_t)(p->lab6_stride - q->lab6_stride); return (diff > 0) - (diff < 0);`）并指出斜堆 `comp == -1` 约束后，生成结果在模拟边界差值和 10 秒实测中均正确。这说明给 AI 写规格时，关键不变量必须落成“可断言的代码形式/测试用例”，不能只要求口头解释。
  - 框架接口：prompt 要求实现五个接口、定义 `stride_sched_class` 并在 `sched_init` 切绑且保留 RR。AI 初稿满足；仅漏了 `YOUR CODE` 学号标注，已在集成时补上 `2411310`。
- **时间片数与优先级成正比的补充推导**：前文已证任意时刻最大、最小 stride 差不超过 `s_max = BIG_STRIDE / min_priority`。设经过 N 次选取，进程 i 被选 `n_i` 次，其 stride 总增量为 `n_i * s_i`（其中 `s_i = BIG_STRIDE / w_i`）。由于所有进程的 stride 始终落在宽度不超过 `s_max` 的区间内，任意两进程的累计步长增量之差也不超过有界常数 `s_max`，即 `|n_i * s_i − n_j * s_j| ≤ s_max`。两边同除 `N * s_i` 并令 `N → ∞`（`s_max` 为固定常数，除以 N 后趋于 0），得到 `n_i / N ≈ (1 / s_i) / Σ(1 / s_k) = w_i / Σ w_k`，即选取次数（在每次用满时间片的前提下即时间片数）之比收敛于权重之比 `w_i : w_j`。这同时解释了有限 N 下存在约 `s_max / (N * s_i)` 量级的相对波动，N 越大越精确。

### 补充佐证：指导书官方示例同样出现 `1 1 2 2 3`

课程指导书“stride 调度算法执行 make qemu 的大致输出”一节（`lab6_3_5_3_execution_result.html`）给出的官方参考输出为：五个进程 `acc` 分别为 `316000 / 460000 / 620000 / 788000 / 944000`，程序自身输出 **`sched result: 1 1 2 2 3`**，并注明“进程累计执行次数和时间会随运行环境有所波动，但各进程获得的 CPU 时间应大致符合其优先级比例”。可以看到官方示例的比值同样约为 `1 : 1.46 : 1.96 : 2.49 : 2.99`，与本报告 2 秒窗口实测的 `1 : 1.59 : 2.17 : 2.61 : 3.07` 处于同一量级；本次在 `labcodes/lab6` 目录复测时也直接跑出 **`sched result: 1 1 2 2 3`**（`code` 目录同环境另一次为 `1 1 2 3 3`），与指导书官方示例完全一致。

## 五、AI 协作中出现的问题与解决方法汇总（lab6_5 第 4 条）

- **A 阶段**：迁移 Lab5 头文件依赖导致 `current`、`PF_EXITING` 未声明、`do_pgfault` 隐式声明 → 在 `trap.c` 显式包含 `proc.h`、在 `vmm.h` 补齐原型，并对 `kva2page` 入参显式强转。A_probe 仅作框架探针、不占用 RR/Stride 正式类名。
- **B 阶段**：本机默认 QEMU 7.0.0 用原启动参数停在 OpenSBI（内核由 `-device loader` 加载到 `0x80200000`）→ 复用本机已有 QEMU 4.1.1（`QEMU=$HOME/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64`），不改仓库 Makefile；通过重复入队负例验证断言在改链表前触发。
- **C 阶段**：AI 把回绕安全写成报告结论却在比较器用了无符号 `<`，导致 `priority` 出现 PID 6 占比约 10～11.6 倍的畸高 → 改为 `int32_t` 差值比较并修复报告表述；C 本地孤立 Git 历史推送覆盖完整仓库、混入 `obj/` 编译产物并改动 `grade.sh` → 用普通合并（非强推）恢复完整代码与官方原版评分脚本，并新增 `.gitignore` 防止编译产物再次入库。所有问题均已在同一环境用 QEMU 4.1.1 复测闭环。

## 六、本实验对应的重要 OS 原理知识点及未覆盖的知识点（lab6_5 第 5、6 条）

**已对应的重要知识点（含义、关系与差异）**

| 本实验知识点 | 对应 OS 原理知识点 | 含义、关系与差异 |
|---|---|---|
| `struct sched_class` 函数指针与 `sched.c` 框架 | 机制与策略分离（Mechanism vs. Policy） | 原理上要求底层“怎么切上下文”与上层“选谁运行”解耦；实验中 `schedule` 只管状态迁移和调用接口，RR/Stride 只管候选顺序，差异在于工程上用 C 结构体函数指针模拟多态而非面向对象继承。 |
| `struct run_queue`（`run_list` 与 `lab6_run_pool`） | 进程状态模型与就绪队列 | 原理上进程分就绪、运行、阻塞等状态，就绪进程组织在就绪队列；本实验为简化把“正在运行的 current”与“可运行”共用 `PROC_RUNNABLE` 状态，用是否处于队列/是否等于 `current` 区分，且 `idleproc` 单独处理不入队。 |
| RR 的 `MAX_TIME_SLICE`、`time_slice` 与 `need_resched` | 分时调度、时间片轮转与抢占式调度 | 原理上时间片结束应触发抢占；实验中 `proc_tick` 只置 `need_resched` 标志，真正切换推迟到返回用户态前或 idle 循环，体现“抢占触发点”与“安全切换点”的差异。 |
| Stride 的 `pass = BIG_STRIDE / priority`、`stride` 与 `proc_stride_comp_f` | 优先级比例调度（Proportional-Share Scheduling） | 原理上按权重比例分配 CPU 份额，stride 用“累计进度”隐式实现动态优先级，权重越大步长越小、被选中越频繁；它不同于静态优先级抢占（那种模式低权重会饥饿），在持续就绪条件下可实现无饥饿的份额比例。 |
| 斜堆（skew heap）优先队列 | 优先队列数据结构在调度器中的应用 | 原理上优先队列支持按关键字快速取最小元；斜堆是自调整二叉树堆，不严格保持平衡但摊还 O(log n) 且合并方便，契合本实验单核关本地中断下的入队/出队场景。 |

**OS 原理中很重要、但本实验未对应上的知识点**

- **多级反馈队列（MLFQ）、动态优先级调整与防饥饿老化（Aging）**：原理中用于兼顾交互响应与吞吐并防止低优先级饥饿；本实验 `lab6_priority` 由进程显式调用接口设定后保持静态，调度器不会根据 CPU/IO 行为动态升降优先级，也没有等待时间老化机制。
- **短作业优先（SJF）与最短剩余时间优先（SRTF）**：原理上按估计运行时间最小优先以优化平均周转时间；本实验未估计或记录进程的下次 CPU 突峰（burst）长度，无法做 SJF/SRTF（Challenge 1 选做范畴，未实现）。
- **Linux CFS（完全公平调度器，vruntime 与红黑树）**：原理上用 `vruntime` 和 Nice 值权值表在持续内存序红黑树上实现逼近完全公平；本实验用固定 `BIG_STRIDE` 步长的 Stride 模拟权重比例，不做 CFS 的 NICE 权重映射与精确 `vruntime` 缩放（Challenge 2 明确不计成绩，未实现）。
- **多核（SMP）调度的负载均衡、CPU 亲和性与跨核同步**：原理上包含每核运行队列、跨核迁移、工作窃取、亲和性掩码及队列自旋锁；本实验仅在单核下通过关本地中断保护唯一队列，`current`、队列锁均非每核结构，不具备多核并行调度正确性。
- **实时调度（RM/EDF 截止期保证）与 NUMA/能耗感知调度**：原理上面向硬实时任务的截止期可调度性分析或 NUMA 节点内存亲和性优化；本实验没有任何截止期、周期或内存拓扑感知机制。
