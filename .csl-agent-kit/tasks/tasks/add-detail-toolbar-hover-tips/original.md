# 为详情工具栏图标添加悬停提示

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 19:32) |
| Artifacts | [Artifacts](../artifacts/add-detail-toolbar-hover-tips/) |
| Kind | Task |

## Target
- [x] T1: 为截图红线标出的四个详情工具栏图标添加准确的鼠标悬停提示，沿用应用当前语言，不改变按钮操作和布局

## Scope

仅覆盖截图红线标出的浏览器、刷新／停止、快照和复制链接按钮；不修改前进后退按钮、操作行为、工具栏布局或其他未提交改动。不运行测试套件，不提交推送。

## Plan

1. 核对实际详情窗口入口及四个按钮的动作和本地化。
2. 保留原生help提示，将完整28×28区域放入按钮标签并补齐可访问名称。
3. 执行Debug构建、动作／布局差异核对及本地化检查，记录验证限制。

## Decisions

用户已确认上述四个按钮的悬停提示范围。沿用系统原生help，不创建自定义浮层或AppKit桥接。

## Execution Log

### 001 — 现有提示与实际入口

SeahorseApp的item-detail场景经ItemDetailWindowView、ItemDetailView进入BookmarkDetailContentView。四个按钮原本已有help，Localizable.xcstrings包含英文、简繁中文、日语和韩语全部六种状态文案。实际正在运行的详情窗口AX读取也包含这四个help值，故不能将旧版描述为完全没有提示。原布局把28×28 frame放在Button外层，标签只有图标；本次将frame及contentShape放进标签，使整个区域成为按钮内容，并为四个按钮添加对应的本地化accessibilityLabel。刷新和快照的提示与名称均按原状态条件切换，不修改动作闭包。

### 002 — 构建及最终核对

Debug构建成功，耗时47.554秒，见evidence/build.log。静态核对六个按钮动作与Git基线一致；四个目标按钮均将28×28矩形放入标签并保留help，工具栏spacing、padding和尺寸未变。六个状态文案的五语翻译齐全，窗口locale注入和动态LocalizedStringKey条件保留，差异空白检查通过。见evidence/source-checks.log。初版检查脚本的正则误将无闭包快照按钮后的内容包括在匹配中，调整匹配边界后检查通过；没有因此修改产品代码。没有操作新产物的真实鼠标悬停，不能宣称逐个提示气泡已目视验证；现有运行窗口的AXhelp读取仅证明修改前提示元数据已存在。没有覆盖文件内既有的LocalizedMessage及快照本地化改动。

## Task Summary

**详情工具栏**：[预览组件](../../Seahorse/Views/Previews/) 在BookmarkDetailContentView四个目标按钮的图标标签内设置28×28 frame和矩形contentShape，保持原生help，并加入对应的本地化accessibilityLabel；刷新和快照提示随现有状态条件切换，按钮动作及外观尺寸保持不变。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 原生help和contentShape，无新桥接、状态或自定义提示层。 | 原help本已存在，本次主要完善区域和语义，不声称发现或消除了系统提示延迟。 |
| 稳定性 | A | Debug构建、按钮动作比较和布局常量核对通过；六种状态文案五语齐全。 | 未在新构建逐个真实悬停，弹出时机和位置未目视检查。 |
| 完整性 | A | 四个按钮的完整标签区域、原生help及本地化可访问名称全部覆盖，行为布局保留。 | 系统提示展示采用原生实现；无新产物提示气泡截图。 |

## Result

- T1: 四个图标均保留原生help，完整28×28标签区域加入contentShape和本地化可访问名称，动态状态条件保留；Debug构建、动作/布局及五语文案检查通过。未实测新版本提示气泡的弹出时机和位置，未运行测试套件。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 单个视图四个按钮的悬停区域和可访问语义调整，复用已有本地化help，不改操作或布局常量。
- Snapshot: tasks/artifacts/add-detail-toolbar-hover-tips/evidence/manifest.json
- Evidence: tasks/artifacts/add-detail-toolbar-hover-tips/evidence/source-checks.log; tasks/artifacts/add-detail-toolbar-hover-tips/evidence/build.log
- Result clarity: 四个目标按钮及六种状态提示已明确，未扩展到前进后退或其他工具栏。
- Bounded impact: 仅四个标签的frame/contentShape和accessibilityLabel变动，无新状态或业务逻辑，现有动作保持一致。
- Low risk: 原生SwiftUI修饰符，局部可回退，未涉及持久化、权限、网络、数据格式或发布行为。
- Sufficient verification: Debug构建通过；动作与布局常量比较、六种状态五语文案核对和差异空白检查通过，真实悬停气泡未测已记录。
- Task fingerprint: 5c260696cd6f8072fe85b03ba1e1310b4a7b4c3081a047a566ad701b11e3af45

## Verification

- Passed: 最终源文件及构建和静态检查证据SHA-256核对通过，构建成功标记存在；自评与最终观察一致。
