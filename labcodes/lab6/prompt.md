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

# Lab6 B 阶段规格与提示词 · 刘梓涵 2410683

## 原始任务提示词

> Lab6 我的 A 部分已经完成并上传 GitHub，前序实验代码、PCB 初始化、时钟中断和通用调度框架都已经补齐，通过了框架专项测试。
>
> 仓库地址：https://github.com/KairyOwen/NKU26-27OS-/tree/lab6
>
> 请 B 直接在 lab6 分支的现有代码基础上完成 Round-Robin 调度算法，主要修改 code/kern/schedule/default_sched.c，记得将对应 YOUR CODE 替换为自己的学号，并补充实验报告、AI 提示词和运行截图。
>
> B 完成之后交给 C 实现 Stride 调度算法和最终集成，保留 RR 实现。评分脚本会同时测试两套调度算法，所以最后由 C 运行完整的 make grade。
>
> 具体分工和报告要求已经写在仓库的分工.md 中，大家直接在现有文件上追加即可，不要覆盖前面成员的内容。http://oslab.mobisys.top/lab2026/_book/

## function2 规格与复现提示词

以下根据实际实现和验证步骤整理，供复现使用。Codex 参与了代码编写、测试脚本设计、QEMU 运行与截图、日志核对及报告撰写。

> 从 06273a9 开始，先读分工.md、sched.c、sched.h、proc.h、list.h 和 tools/test_lab6.c。用学号 2410683 标注 function2，实现 RR_scheduler 的五个接口。检查清零后独立初始化的队列，尾插前拒绝重复节点，保留有效余片，超限或耗尽按 rq 上限重置。pick_next 只查看队首，空队列返回 NULL。摘除后恢复节点自环并更新归属和计数。tick 到零只请求调度。请说明 idle 和选中自身由谁处理。
>
> 在独立副本中先运行正式 make qemu，再单独调用课程 RR 测试。用两个 PCB 和非默认上限检查队列顺序、计数、余片与到期边界。追踪 priority 前两轮子进程调度，单独启动一次验证重复入队断言。若停在 OpenSBI，检查 QEMU 版本和入口，优先复用本机课程环境。保存真实输出与截图，区分正常结束路径和故意触发的断言。对照 Lab5 同名函数，分析时间片、优先级和多核扩展。保留 A 的内容、Stride 骨架和评分脚本，将完整评分留给 C。

# Lab6 C 阶段规格与提示词 · 李镕吉 2411310

## 原始任务提示词

> Lab6 的 A、B 部分已经完成并上传 GitHub，前序实验代码、PCB 初始化、时钟中断、通用调度框架和 RR 调度算法都已补齐。
>
> 仓库地址：https://github.com/KairyOwen/NKU26-27OS-/tree/lab6
>
> 请 C 直接在 lab6 分支的现有代码基础上完成 Stride 调度算法，主要修改 code/kern/schedule/default_sched_stride.c 和 code/kern/schedule/sched.c 的绑定，记得将对应 YOUR CODE 替换为自己的学号，并补充实验报告、AI 提示词和运行截图。
>
> C 完成之后运行完整的 make grade。保留 RR 实现，评分脚本会同时测试两套调度算法。
>
> 具体分工和报告要求已经写在仓库的分工.md 中，大家直接在现有文件上追加即可，不要覆盖前面成员的内容。

## function3 规格与复现提示词

以下根据实际实现和验证步骤整理，供复现使用。

> 从现有 lab6 代码开始，先读分工.md、sched.h、proc.h、skew_heap.h 和 tools/test_lab6.c。用学号 2411310 标注 function3，在 default_sched_stride.c 实现 stride_scheduler 的五个接口。比较器以 lab6_stride 为键；init 清空斜堆根指针；enqueue 重置时间片后插入；pick_next 取根节点并增加 BIG_STRIDE / priority，零权重回退到 1；dequeue 用 skew_heap_remove 摘除；proc_tick 减片到零请求调度。在 sched_init 中将 sched_class 绑到 stride_sched_class，保留 RR 实现和 default_sched_class。
>
> 解释权重比例、最大差界的归纳证明及成立条件，说明 32 位无符号回绕为何安全及 BIG_STRIDE 的选取依据。运行 priority 比较 RR 与 Stride 的 acc 分布，记录 make grade 输出。保留 A、B 的内容，追加 C 的报告、日志和截图。

## 集成修复与合并复现提示词（2410683 协助集成修复）

以下为本轮修复远端分支、校正回绕比较器并用官方脚本复测时使用的规格与提示词，用于复现最终交付状态。

> 先核对远端 lab6（27d48f3，仅 5 个文件且无共同祖先）与本地 B 交付（f54fd68，完整 129 文件）的差异。在 f54fd68 所在分支执行 git merge --allow-unrelated-histories --no-commit 保留双方提交记录，不强推；冲突文件按分工边界解决：恢复官方原版 code/tools/grade.sh（不改 inject.py 和 test_lab6.c），恢复 A、B 的 report.md 与 prompt.md 原文且顺序保持 A→B→C。合入 C 的 default_sched_stride.c 主体和 sched.c 的 stride_sched_class 默认绑定，将 //lab6 function3 YOUR CODE 改为学号 2411310。
>
> 检查 C 的比较器：skew_heap_merge 判断 comp(a,b)==-1，故返回值必须是 -1/0/1；uint32_t 直接比较无法处理回绕，应改为 int32_t diff = (int32_t)(p->lab6_stride - q->lab6_stride); return (diff > 0) - (diff < 0);，并结合 BIG_STRIDE=0x7FFFFFFF、最大差界 s_max <= BIG_STRIDE < 2^31 论证回绕安全。检查 stride_init 重置 max_time_slice、enqueue 防重复入队断言、dequeue 后 skew_heap_init 清理节点。
>
> 在 WSL 中用 QEMU 4.1.1（$HOME/qemu-4.1.1/riscv64-softmmu/qemu-system-riscv64）和 PATH=$HOME/riscv/bin:$PATH 实测：先跑正式 Stride 绑定的 make qemu 记录 priority 的 acc、sched result 和内存检查，再在临时副本切回 RR 跑同环境对照，最后运行未修改的官方 make grade QEMU=... 确认 Total Score: 60/60 和退出码 0。用真实日志和截图更新 C 的报告、提示词、图片与日志链接，如实解释短窗口离散选取比例（可用斜堆模拟对照），最后普通 push 并在独立目录重新克隆 lab6 分支验证可编译、评分通过。

## 最终官方合规核对与目录对齐提示词（2410683）

> 对照课程指导书 lab6_5_labs_requirement.html 与 lab6_2_1_exercises.html 逐条核验当前 lab6 分支。要求：保持 A、B 报告与提示词原文不动；检查所有 lab2–lab6 注释保留且 YOUR CODE 全部替换为对应学号（function1-1 2412101、function1-2 2412101、function2 2410683、function3 2411310）。将 Stride 比较器函数名对齐指导书列出的 static int proc_stride_comp_f。在保留现有 code/ 与 report/ 目录的同时，建立与 code/ 同步的 labcodes/lab6/ 完整目录（含 Makefile 源码、report.md、prompt.md、images/、logs/），确保 report.md 在 labcodes/lab6 下相对链接全部有效，满足“实验报告存放在 labcodes/lab6 目录下”。补充报告中模块一六问速查、RR 优缺点与 Lab5 对比后果、AI 生成结果是否满足 prompt 的分析、lab6_5 要求的 OS 原理对应与未覆盖知识点清单，并引用指导书官方示例输出 sched result: 1 1 2 2 3 说明短窗口比值正常。最后新增 .gitignore 忽略 obj/、bin/，分别在 code/ 和 labcodes/lab6/ 下用官方原版 grade.sh 跑 make grade 验证 60/60，推送后独立克隆复核。
