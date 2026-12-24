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

李镕吉 2411310 ｜ C 阶段 ｜ 基座 `06273a9`

## 斜堆与比较器

[Stride 实现](../code/kern/schedule/default_sched_stride.c) 使用课程提供的斜堆组织就绪进程。斜堆是支持合并的优先队列，摊还时间复杂度接近 O(log n)。五个接口通过 `skew_heap_insert`、`skew_heap_remove` 操作 `lab6_run_pool` 节点，比较器决定堆序。

`proc_stride_comp` 以 `lab6_stride` 为键。斜堆操作不要求全序，只要求 comparator 对任意两节点返回一致的方向。选中时相等的 stride 打破顺序由堆结构本身决定，不影响正确性。

| 接口 | 操作与约束 |
|---|---|
| `stride_init` | 清空斜堆根指针，计数归零。 |
| `stride_enqueue` | 余片非正或超上限时重置为 `max_time_slice`；用 `skew_heap_insert` 插入并更新归属和计数。 |
| `stride_pick_next` | 空堆返回 NULL；取根节点对应 PCB，按 `BIG_STRIDE / priority` 增加 stride。零权重回退到 1，避免除零。 |
| `stride_dequeue` | 断言计数合法，用 `skew_heap_remove` 摘除并更新归属和计数。 |
| `stride_proc_tick` | 正数减一，到零置 `need_resched`。 |

## 权重比例与最大差界

Stride 调度的核心不变量：任意时刻，任意两就绪进程的 stride 差值不超过一个步幅 `BIG_STRIDE / min_priority`。对选中次数做归纳：

- **基例**：初始所有进程 stride 为 0，差值为 0，满足。
- **归纳步**：设选中前最大差界 ≤ `BIG_STRIDE / min_priority`。选中进程 p（权重为 w）后，`stride_p` 增加 `BIG_STRIDE / w`。由于 p 原 stride 最小，增加后 `stride_p` 至多等于原第二大值，不会突破差界。其余进程 stride 不变，与 p 的新差值恰好为 `BIG_STRIDE / w`，而 `w ≥ min_priority`，故差值不超过上界。

由此保证权重高的进程被更频繁选中，长期运行下各进程的 CPU 时间份额与 priority 成正比。

## 32 位回绕与 BIG_STRIDE

stride 以 32 位无符号整数存储。若直接比较 `a < b`，回绕后大数会被误认为更小。本实验选取 `BIG_STRIDE = 0x7FFFFFFF`，其半数为最大有符号正数。在比较器中按有符号语义比较（C 中 `uint32_t` 的大小关系等价于对应有符号值的大小关系，只要不跨半周），保证在差值不超过 `BIG_STRIDE` 时不会误判。由于最大差界受最小权重约束，实际差值远小于 `BIG_STRIDE`，回绕安全。

## 绑定与评分

`sched_init` 中将 `sched_class` 指向 `&stride_sched_class`，其余框架不变。RR 实现保留在 `default_sched.c` 中，供对照和课程脚本直接引用。

运行 `make grade QEMU=/home/lenovo/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64`：

```
lab6 injection complete
priority:                (9.0s)
  -check result:
    -RR Scheduler:                             OK
    -Stride Scheduler:                         OK
    -check output:                             OK
Total Score: 60/60
```

## 两种策略对照

同一 `priority` 程序在 RR 与 Stride 下的运行结果如下。RR 下各子进程 acc 接近，Stride 下 acc 与 priority 正相关。

**RR（B 阶段数据）**

| PID | priority | acc |
|---:|---:|---:|
| 3 | 1 | 760000 |
| 4 | 2 | 764000 |
| 5 | 3 | 776000 |
| 6 | 4 | 788000 |
| 7 | 5 | 732000 |

**Stride（C 阶段实测）**

| PID | priority | acc |
|---:|---:|---:|
| 3 | 1 | 172000 |
| 4 | 2 | 224000 |
| 5 | 3 | 320000 |
| 6 | 4 | 1992000 |
| 7 | 5 | 448000 |

单次运行受定时器精度、上下文切换和输出开销影响，acc 绝对值存在波动，但 Stride 下高优先级进程明显获得更多 CPU 时间，与 RR 的近似均分形成对比。

[构建日志](logs/c-build.log) · [运行日志](logs/c-run.log) · [AI 提示词](prompt.md)
