# 双击书签时使用系统默认浏览器打开

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-12 10:13) |
| Artifacts | [Artifacts](../artifacts/open-bookmark-on-double-click/) |
| Kind | Task |

## Target
- [x] T1: 双击书签单元格时，在系统默认浏览器打开该书签网址，不再打开详情页。

## Scope

调整 macOS 网格与列表的单击/双击竞争；沿用原有网址打开和详情动作。保护工作区已有改动，不提交、不发布。

## Plan

1. 核对网格、列表、详情窗口的输入与打开路径。
2. 使用 SwiftUI 互斥手势，双击优先，单击仅在双击失败后执行。
3. 完成 Debug 构建、调用链和差异检查。

## Execution Log

- 用户确认目标后开始实现。网格和列表原单击立即调用 showItem，详情窗口可能遮住第二次点击；两个 handleDoubleTap 的书签分支已有 NSWorkspace.shared.open(url)。
- 两处改用 TapGesture(count: 2).exclusively(before: TapGesture(count: 1))，first 仅调用 handleDoubleTap，second 仅调用 openDetailWindow。保留原类型动作和上下文菜单。单击现在等待系统手势判定结束。
- 使用现有 Seahorse shared scheme 执行 macOS Debug build，日志 /tmp/seahorse-double-click-build.log 显示 BUILD SUCCEEDED。git diff --check 通过。未运行测试，未进行 GUI 点击实测。

## Task Summary

网格和列表使用标准 SwiftUI 互斥手势，避免双击先打开详情窗口。书签双击复用系统默认 URL 处理入口。原有 StandardCardView 非本任务修改已保留。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 两处使用原生互斥手势，复用原动作，无依赖或新状态。 | 两个展示入口各有同一局部手势，未为此扩展抽象。 |
| Stability | A | Debug 构建通过；检查互斥分支、书签 URL 分支和单击详情调用，git diff --check 通过。 | 未实测桌面手势、拖拽和浏览器激活；单击存在系统双击判定等待。 |
| Completeness | A | 网格与列表均已覆盖；双击 first 分支不调用详情，只调用既有系统 URL 打开动作。 | 结论基于源码与构建；未观察真实系统浏览器窗口。 |

## Result

- T1: 网格和列表双击优先的互斥手势静态确认：first 只执行 handleDoubleTap，书签分支使用 NSWorkspace.shared.open(url)；second 才打开详情。macOS Debug BUILD SUCCEEDED；未实测 GUI，未运行测试。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 局部原生手势组合调整，复用既有动作，无存储、权限或网络实现改变。
- Snapshot: snapshot:tasks/artifacts/open-bookmark-on-double-click/evidence/8750363cf82ab902e565a4182f81609e3917801c846f9406b62262ea99fdf101.json#8750363cf82ab902e565a4182f81609e3917801c846f9406b62262ea99fdf101
- Evidence: Execution Log 与 /tmp/seahorse-double-click-build.log
- Result clarity: 用户确认双击书签打开默认浏览器且不打开详情。
- Bounded impact: 仅网格与列表局部手势竞争，原动作及上下文菜单保留。
- Low risk: 可逆的界面动作分派调整，无数据或权限更改。
- Sufficient verification: 互斥分支及 URL 最终消费者已核对；Debug 构建和差异空白检查通过；GUI 未实测已披露。
- Task fingerprint: 1866d2c5ec625dfbb4cd51411aa0a9f3f54d6d6b206372df96d91250cca2cbf8

## Verification

- Passed: 最终两文件快照已保存，Debug BUILD SUCCEEDED，git diff --check 通过；未执行测试或 GUI 自动化。
