# Lab6 A 阶段规格与提示词

以下是根据任务和本次实现整理的可复用问题，非逐字聊天记录。前序代码取自小组 Lab5 必做版，按 Lab6 接口补齐。

## 1-1 新 PCB

规格要求保留原字段初始化，新增六个字段在唤醒前确定，且不改变队列成员或计数。

> 我看 wakeup_proc 已经负责入队，alloc_proc 里应该只初始化节点。run_link 自环和斜堆节点清空分别对应什么不变量？time_slice 从 0 开始时，优先级是否也能取 0？请结合 proc.h、list.h 和 skew_heap.h 补全 function1-1，保留前序初始化，用首次入队前的断言验证，学号 2412101。

## 1-2 时钟

规格要求每次 S 态时钟中断续设事件、计数、在 current 有效时转发一次，保留其他原因的处理。

> Lab5 每 100 ticks 才置 need_resched，如果新框架上限是 5 ticks，继续沿用会发生什么？请沿 interrupt_handler、sched_class_proc_tick 和 trap 返回路径检查职责，补全 function1-2。current 为空时也要续设事件，别在中断里直接切进程。沿用学号 2412101。

## 1-3 框架

规格要求可运行者只入队一次，选择与出队各一次，空队列回退 idle，恢复进入前的中断状态。

> schedule 里如果 pick_next 又选中了 current，还需要 dequeue 吗？请结合 wakeup_proc 和 idle 的特殊处理，补好缺失的 schedule，画出普通进程、idle、阻塞三条路径。怎样临时验证接口，又不占用组员的两个正式调度类？

验证时发现头文件依赖变化，修复与运行结果见报告。后续 RR、Stride 的完整提示词由对应实现者随代码追加。
