# 将卡片详情窗口打开延迟降到 100 ms 以内

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 20:45) |
| Artifacts | [Artifacts](../artifacts/speed-up-detail-window-opening/) |
| Kind | Task |

## Target
- [x] T1: 在本机实际点击 macOS 网格卡片和列表行，从鼠标松开到可见详情显示正确条目小于 100 ms，覆盖应用启动后首次打开和已有窗口切换条目。
- [x] T2: 保留单击打开详情和双击动作，书签网页在窗口显示后可继续异步加载。

## Plan

1. 隔离卡片对详情状态的观察，减少开窗时的网格重算，并将网页创建移出详情首次布局。
2. 在运行中的应用核对开窗、条目切换、单击及双击路径。以实际输入时间和窗口显示为准，按结果继续收敛。

## Execution Log

### 001 — 确认验收目标

用户确认 100 ms 目标。此前 Debug 版网格点击到 SwiftUI 详情更新实测 718–840 ms。主线程采样观察到开窗过程中重新计算网格卡片，以及应用激活时同步读取菜单的辅助功能属性。现有日志起点位于单击手势回调内，本次补测从鼠标松开开始的时间。

### 002 — SwiftUI 原有窗口场景仍超时

针对详情状态改用按属性观察，新增菜单刷新合并处理，将 WebView 创建移到首轮布局后。隔离资料库中的第一版在网格回调后 245.4 ms 触发窗口 `onAppear`，换条目为 100.3 ms。随后使用轻量标题占位并尝试关闭窗口动画。在当前显示器上，从输入到 ScreenCaptureKit 帧识别到标题仍耗时 275.4 ms，因此改为预先创建原生详情窗口来做下一组对照。

### 003 — 原生窗口排序与详情挂载分开

首次打开的原生窗口排序降至单击回调后 6.7 ms。网格切换排序为 3.9 ms，列表切换为 5.4 ms。一次列表切换的 ScreenCaptureKit 帧在回调后 32.5 ms 识别到正确条目，完整编辑区和 WebView 之后加载。该次自动化鼠标事件不提供可用的松开时间戳。列表双击的浏览器动作回调已触发，后续增设对第二次单击的抑制。另一次首开中窗口被主窗口盖住，随后补上原生前置行为。

### 004 — 最终产物的四种开窗场景

最终 Debug arm64 构建成功。使用独立 Bundle ID 和临时目录中的 418 条书签，借助 WindowServer 确认实验主窗口在前，从注入鼠标松开事件的时钟采样计时。ScreenCaptureKit 的首次正确标题帧分别为网格首开 56.14 ms、网格切换 55.29 ms、列表首开 42.43 ms、列表切换 45.48 ms。分别用两个新进程测量网格首开和列表首开。网格和列表上的双击分别触发一次原浏览动作回调，随后更新详情的 WebView 与导航。`⌘W` 关闭详情后窗口离屏，主窗口仍显示。另一次列表切换的工具在注入事件前未能确认主窗口，未产生计时。确认详情标题先显示，完整编辑区可在阈值后挂载。详见[计时数据](../artifacts/speed-up-detail-window-opening/evidence/detail-window-latency.json)。

### 005 — 修正快速切回已挂载条目

审查第一轮确认 A→B→A 可遗留 B 的标题并失去 A 的完整详情。每次请求先取消前一次挂载任务。若所选条目已有详情视图，立即恢复其可见性并隐藏占位标题。使用实际 AppKit 窗口实现和最小资料替身确定性触发序列。原快照的 `ItemDetailWindow.swift` 文件哈希与复现输入一致，修复前立即和延迟检查均失败，修复后均通过。常规切换、关闭和重开也通过该诊断。随后重新构建整应用，并在两个新进程复测。鼠标松开到正确标题合成帧，网格首开 56.55 ms、切换 61.11 ms，列表首开 37.28 ms、切换 46.44 ms、关闭后重开 42.43 ms。网格和列表书签双击各触发一次原动作。详见[复测数据](../artifacts/speed-up-detail-window-opening/evidence/detail-window-latency-after-review.json)和[独立诊断脚本](../artifacts/speed-up-detail-window-opening/evidence/window-sequence.swift)。

## Task Summary

**macOS 详情窗口**。[详情视图目录](../../Seahorse/Views/Previews)。应用启动时创建离屏原生窗口。点击后立刻呈现当前条目标题，随后挂载 SwiftUI 详情和网页。复用窗口并处理关闭和被新窗口截获的连续双击。

**详情入口与共享状态**。[应用源码](../../Seahorse)。详情选择改为按属性观察，统一网格、列表、Agent 和解析问题入口的开窗路由。单击立即打开，双击继续执行原动作。

**菜单本地化**。[辅助工具](../../Seahorse/Utilities)。应用激活及菜单项变化时合并刷新，避免在焦点切换中递归读取菜单的辅助功能属性。

## Self Assessment

| 维度 | 等级 | 依据和证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | A | 先试现有 SwiftUI 窗口和轻量视图，实测首帧仍超过 100 ms。原生窗口提供离屏准备和单独排序，详情主体继续复用现有 SwiftUI。 | AppKit 桥接和双击转发增加一处窗口生命周期和输入边界。 |
| 稳定性 | A | 修复后用原窗口类对比复现快速往返状态，Debug 构建通过。实际应用复测了四种开窗、双击、网页加载以及 `⌘W` 关闭重开。 | 仅核对 macOS 26.5.1 与单台机器。快速往返诊断使用测试资料和最小详情视图替身，未覆盖所有显示器状态和辅助功能组合。 |
| 完整性 | A | 最新构建的网格和列表首开、切换以及重开均在 100 ms 内，正确标题经屏幕帧识别。 | 每项的有效样本仅一次。完整编辑区在首帧之后挂载，网页异步加载。 |

## Result

- T1: 修复后 Debug arm64（dylib UUID 21AE8887-00E5-34BD-B377-F6123B32E97D）合成帧实测。网格首开 56.55 ms、网格切换 61.11 ms、列表首开 37.28 ms、列表切换 46.44 ms、关闭后重开 42.43 ms。以窗口源码和最小替身复现快速 A→B→A，修复前失败、修复后立即恢复且稳定。
- T2: 当前构建的真实鼠标路径中，网格和列表书签双击分别触发一次原浏览动作回调。网页开始晚于首个可见标题。⌘W 关闭后主窗口仍显示，再打开复用同一窗口编号。未验证图片、文本双击和完整多语言组合。
- Review gate: Passed — 第二轮独立审查无发现。TR-1 已核对，取消旧挂载并同步恢复原视图，精确序列对照复现与当前源码一致。父会话机械校验通过。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 变更原生窗口显示路径，涉及 AppKit 与 SwiftUI 生命周期、快速切换、窗口焦点及双击。
- Snapshot: snapshot:tasks/artifacts/speed-up-detail-window-opening/evidence/52e672233b234c0bc9c39fdb66c7092d7212b65e8053996c47ae2cd82a6795f1.json#52e672233b234c0bc9c39fdb66c7092d7212b65e8053996c47ae2cd82a6795f1
- Evidence: 当前 Result、Execution Log 005、修复前后快速切换诊断和当前构建的四场景采样。
- Task fingerprint: 2ae389646e95d408853ac88a53d5c820269f689fc05c4c61434d391e7bd68c03
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/speed-up-detail-window-opening/reviews/round-01.md) | snapshot:tasks/artifacts/speed-up-detail-window-opening/evidence/dc4076b97474576424c4711db7e7061577a881bbe2b7f8fae8e03beb106a0455.json#dc4076b97474576424c4711db7e7061577a881bbe2b7f8fae8e03beb106a0455 | findings | 473742f0b9f1a9393061cada474c106539da756140d6d36d4ab34afa11681275 |
| 02 | [Round 02](../artifacts/speed-up-detail-window-opening/reviews/round-02.md) | snapshot:tasks/artifacts/speed-up-detail-window-opening/evidence/52e672233b234c0bc9c39fdb66c7092d7212b65e8053996c47ae2cd82a6795f1.json#52e672233b234c0bc9c39fdb66c7092d7212b65e8053996c47ae2cd82a6795f1 | no blocking findings | bbd9d04c0f6d2f5c480d76be3dcb95573f6ccac8176f2105b1b54a7eacfe464a |

## Verification

- Passed: 对当前审查快照及两份反馈执行完整机械校验。复算五个显示时延均低于 100 ms。四种网格和列表入口场景及关闭后重开已使用本机 Debug 构建采样，核对网页创建顺序与两个双击回调。快速切回诊断新旧状态与复审相符。未运行项目测试套件。
