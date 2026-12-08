# 排查点击卡片后详情窗口打开延迟

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 19:47) |
| Artifacts | [Artifacts](../artifacts/diagnose-detail-window-opening-delay/) |
| Kind | Task |

## Target
- [x] T1: 追踪点击卡片到详情窗口可见的实际路径，用源码和可获取的运行证据定位可感知延迟的原因及触发条件。

## Plan

1. 用现有性能日志定位从点击回调到窗口出现的耗时。
2. 对照首次打开、再次打开及进入网页导航的时机，核对与网格和列表手势的关系。

## Execution Log

### 001 — 现有日志记录一次 674 ms 的开窗

运行中的 Debug 进程在 19:39:03 收到一次网格书签点击。回调到 `showItem` 为 1.0 ms，`openWindow` 返回累计 673.0 ms，详情根视图出现累计 673.9 ms。`WKWebView` 在调用返回前创建，创建段约 55.8 ms。网页开始导航发生在窗口出现之后。

### 002 — 在当前 Debug 进程复测今日热榜

从网格切换到今日热榜。一次执行在回调后 840.2 ms 触发窗口 `onAppear`，其中 WebView 创建段 60.5 ms，导航在回调后约 1,728 ms 才开始。另一次切换复用现有窗口，`openWindow` 在 45.7 ms 返回，详情根视图观察到条目变化时为 718.0 ms，WebView 创建段为 49.3 ms。重复打开同一条书签在 34.6 ms 返回，没有观察到新的 WebView 创建日志。

### 003 — 确认主线程的工作范围

卡片回调先发布共享详情状态，再调用 `openWindow`。详情窗口使用 `.id(item.id)`，切换条目时重建详情视图。书签分支同步创建 WebView 并发起异步导航。对 840.2 ms 的复测采样，主线程栈包含 `openWindow`、AppKit 窗口焦点更换、SwiftUI 图更新和 `StandardCardView.body` 的重算。也观察到应用激活时菜单本地化同步读取辅助功能属性。现有证据没有拆出共享状态、焦点、菜单和各视图布局的独立耗时，也没有测量物理鼠标事件到 SwiftUI 回调的区间。参见[已脱敏的日志和采样帧](../artifacts/diagnose-detail-window-opening-delay/evidence/detail-open-trace.json)。

## Task Summary

本次为只读诊断，未改项目组件。

## Self Assessment

| 维度 | 等级 | 依据和证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 采用现有的分阶段日志、实际卡片点击与主线程采样定位耗时。 | 采样只观察现有执行路径。 |
| 稳定性 | A | 两次今日热榜复现和其他书签对照均显示窗口更新早于网页导航，主线程栈与源码一致。 | 仅测本机 Debug 版本，未将焦点、菜单与视图重算分别计时。 |
| 完整性 | A | 定位到选择新条目触发开窗和同步视图更新，量化了窗口、WebView 和导航阶段。 | 单击回调前、窗口首帧和列表模式没有运行计时。 |

## Result

- T1: 本地 Debug 进程的两次今日热榜触发分别在 840.2 ms 出现详情根视图和 718.0 ms 更新现有详情，WKWebView 创建段为 60.5 与 49.3 ms，网页导航随后才开始。主线程采样证实开窗焦点切换、SwiftUI 图更新和卡片重算，源码确认新条目使详情整棵视图重建。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R0
- State: Current
- Reason: 用户要求诊断。使用现有日志和系统采样，无产品文件改动。
- Snapshot: trace-json-sha256:c928a39fe807fcf74845235d4635450805470dc17ea1c4dac34d889da4299e45
- Evidence: Execution Log 001–003 与 ../artifacts/diagnose-detail-window-opening-delay/evidence/detail-open-trace.json
- Task fingerprint: 77e447ca35744564a1414cc6891a16863cfd5218239f0539c9c91c73a492c635

## Verification

- Passed: 核对五组实时网格点击日志、采样帧、运行二进制 UUID 及相关源码调用顺序。另一次切换非今日热榜也有同类延迟，重复点同一条只记录 34.6 ms 的开窗返回。计时始于回调，未拆出各主线程操作的独立耗时。
