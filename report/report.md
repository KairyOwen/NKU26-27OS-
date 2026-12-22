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
