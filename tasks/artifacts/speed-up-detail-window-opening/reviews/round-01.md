# Review round 01

- Schema: task-review-report/v1
- Task: speed-up-detail-window-opening
- Round: 01
- Snapshot: snapshot:tasks/artifacts/speed-up-detail-window-opening/evidence/dc4076b97474576424c4711db7e7061577a881bbe2b7f8fae8e03beb106a0455.json#dc4076b97474576424c4711db7e7061577a881bbe2b7f8fae8e03beb106a0455
- Task fingerprint: 2afa6f848c747b9813a3c05c91819a2bd416a9d7fdc4d49f548679c33f4beb37
- Outcome: findings
- Mode: independent subagent
- Run: a3c379d4-4cf2-4ee1-9a7a-8157418ee0df

## Reviewer feedback

**Review mode**：independent subagent。本轮为只读独立审查，未修改文件、任务状态或记录，未分派子任务，未执行 shell、构建或测试，不给予完成批准。

**Reviewed scope / snapshot**：

审查对象为 `speed-up-detail-window-opening`，指定快照标识为 `dc4076b97474576424c4711db7e7061577a881bbe2b7f8fae8e03beb106a0455`。已读取完整清单，检查所列 11 个源文件中与详情窗口、输入事件及延迟加载有关的代码和可见差异，并追踪必要调用方。无关的本地化、Provider、设置及依赖改动未归入本任务。

验收口径采用已确认的定义：从鼠标松开到详情窗口内**正确条目的首个可见标题**小于 100 ms；完整编辑区与网页可随后加载。

**Findings**：

- **TR-1 · P1 · 快速切回已挂载条目时，会持续显示错误标题并隐藏详情。**
  - **位置**：[ItemDetailWindow.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/Views/Previews/ItemDetailWindow.swift:59)，以及同文件第 83 行的提前返回。
  - **问题**：`present` 用已挂载 host 的条目 ID 判断是否更新标题，但没有恢复此前隐藏的同一个 host。
  - **证据**：存在以下确定的状态转换：
    1. A 的完整详情已挂载，`detailHost.rootView.itemId == A`。
    2. 请求 B：第 59 行条件成立，隐藏 A 的 host，显示 B 标题，并安排延迟挂载。
    3. 在 B 挂载前再次请求 A：host 的 ID 仍为 A，因此跳过标题更新及显示状态恢复；随后取消 B 的挂载任务。
    4. A 的新任务执行时，第 83 行因 host 的 ID 已为 A 而直接返回。此时 B 标题仍可见，A 的 host 仍被隐藏。
    
    [SeahorseApp.swift](/Users/caishilin/Desktop/personal/Seahorse/Seahorse/SeahorseApp.swift:132) 的 `showItem` 允许连续请求，并在每次请求后调用该路径。上述结论来自代码状态推演，本轮未进行 GUI 复现。
  - **影响**：最终选择 A，窗口却持续显示 B 标题，且完整详情不会自行恢复。违反 T1 的“显示正确条目”，需要修复后才能验收该路径。
  - **修复方向**：命中已有同条目 host 时，显式隐藏占位标题并恢复 host 可见性；每次请求都应使可见状态与当前选择一致，不能仅以 host 的 ID 相同为由提前返回。补充 A→B→A、B 挂载前切回 A 的针对性验证。

**Unverified risks**：

- **四场景各只有一个有效性能样本**：作者材料支持网格首开、网格切换、列表首开、列表切换四次观察均低于 100 ms，但不能证明重复操作下的稳定性或长尾。影响 T1；不单独否定这四次观察，也不单独作为本轮新增阻塞项。
- **其他素材类型的实际双击与跨窗口事件序列缺少运行证据**：静态可见原图片打开和网格文本编辑动作仍在，但作者日志只覆盖书签双击。影响 T2；本轮未证实回归，不单独阻止验收，不能记为这些类型已实测通过。
- **快照机械身份未独立验证**：工具不能计算文件 SHA-256、读取指定 Git blob 或执行 `check-evidence`。影响本轮结论与指定快照的绑定；主会话进入最终验收前仍须完成机械校验。本轮未发现具体漂移，不等于快照校验通过。

**Checks performed**：

先检查正式 Target、指定清单、代码及实际入口，再读取作者详细测量。核对了：

- 网格、列表到 `showItem`、原生窗口呈现和延迟挂载的调用链。
- 任务取消、连续切换、窗口关闭、焦点处理和双击转发逻辑。
- 图片及文本双击分支、网页异步创建、详情状态注入。
- `DataStorage.item(for:)` 的实际查找与已删除条目过滤，以及窗口标题桥。
- 全部 `ItemDetailState` 引用与旧 `openWindow(id: "item-detail")` 调用的搜索结果。

退出前重新读取原生窗口实现和完整 manifest，并复核可见差异统计及关键状态路径，未发现具体可见漂移。

**Author evidence examined**：

已完整读取 [detail-window-latency.json](/Users/caishilin/Desktop/personal/Seahorse/tasks/artifacts/speed-up-detail-window-opening/evidence/detail-window-latency.json)。

其中四次首个正确标题帧为网格首开 **56.14 ms**、网格切换 **55.29 ms**、列表首开 **42.43 ms**、列表切换 **45.48 ms**。材料包含输入时钟、ScreenCaptureKit `displayTime`、标题识别结果及应用事件；完整详情出现时间晚于标题，符合此次明确的测量口径。

同时读取了网格和列表书签双击各一次的回调日志，以及构建身份和成功摘要。`⌘W` 行为来自任务记录的作者报告，计时 JSON 未提供其对应原始事件。以上均为读取作者证据，未由本 Reviewer 复跑。

**Coverage limits**：

本轮为静态代码审查和证据核对，没有操作 GUI、独立测量延迟、运行构建或测试，也未验证全部显示器、辅助功能及鼠标序列组合。首次宽范围差异输出被截断，随后使用指定文件的差异与定点读取检查任务相关内容；未将截断输出视为全仓覆盖。

TR-1 是当前代码可确定的正确性缺陷，需要主会话处理。其余未验证项保持为证据边界，不作为已证实缺陷。