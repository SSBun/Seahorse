# 设置标签切换时自动动画调整窗口高度

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 17:43) |
| Artifacts | [Artifacts](../artifacts/animate-settings-tab-height/) |
| Kind | Task |

## Target
- [x] T1: 切换设置顶部标签时，窗口根据当前页内容自动调整高度，并呈现平滑的尺寸过渡动画。
- [x] T2: 保留顶部标签、现有设置功能、普通设置左对齐及 About 内容居中。

## Plan

1. 读取各页自然内容高度，区分分类和标签的当前内容。
2. 移除统一固定高度，通过最小原生窗口桥接按当前内容调整高度并动画过渡；长页限制在屏幕可用高度内滚动。
3. 构建并实际采样切换期间的窗口尺寸，验证短页、长页、分类标签切换和 About 居中。
4. 自检后执行独立只读审查及最终验证。

## Execution Log

### 001 — 高度测量和窗口动画接入

当前设置根视图固定为 600×500。各页均使用 ScrollView，因此直接测量外层得到的只是视口高度；已在各页内部内容栈上采集自然高度，About 在居中占位之前测量，分类与标签分别记录。SwiftUI 保持状态和页面数据的唯一所有者；原生桥接只负责 backing NSWindow 的 setFrame 动画、屏幕高度上限和顶边定位。其作用是覆盖窗口 frame 动画控制缺口，不更改页面动作或数据服务。构建与运行效果待验证，尚未声称动画生效。

### 002 — 运行验证与分类标签修正

首轮运行发现分类/标签的选择 preference 默认值会覆盖当前页，已将默认值改为 nil 并仅合并实际报告的选择。最终构建中分类页752 pt、标签页648 pt，双向切换生效。窗口采样程序使用 CoreGraphics 读取真实窗口边界，已显式关闭 stdout 缓冲，保证采样开始后才触发动作；未开始记录动作的早期样本已被最终样本覆盖。当前未开启 Reduce Motion，普通设置页面业务开关和数据未修改。

### 003 — 自检与动画证据

最终 Debug 构建通过，源码空白检查通过。主显示器采样中 About→Basic 为447→1321 pt、32个不同高度；反向23个不同高度；Category→Tag 为752→648 pt、11个不同高度；反向3个不同高度。四组窗口宽度始终600 pt，屏幕顶部y坐标始终49 pt。另一较小显示器上 Basic、AI、Advanced 均限制为933 pt，About447 pt，Category752 pt、Tag648 pt，记录见 small-screen-sizes.json。通过滚动分别确认 Export、Force Restart 和通知开关可见，未执行这些动作。About实拍保留居中与顶部标签。

## Task Summary

**设置窗口尺寸**：[设置组件](../../Seahorse/Views/Settings/)增加自然内容高度采集和最小 NSWindow 动画桥接，根据当前标签内容调整窗口高度，保留宽度、顶边、屏幕高度限制及减少动态效果偏好；分类标签分段选择独立报告高度，About在居中前测量。

**分类与标签内容**：[管理组件](../../Seahorse/Views/Management/)为既有内容栈增加自然高度报告，不修改管理动作及数据绑定。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 复用既有SwiftUI页面及ScrollView，只增加统一测量与原生窗口动画桥接。 | 未新增依赖或改造页面导航；未发现多余抽象。 |
| 稳定性 | A | Debug构建通过，双向真实窗口采样、屏幕上限及底部滚动入口已检查，分类标签选择问题已修正。 | 未运行测试套件、真实管理写操作或系统Reduce Motion切换；减少动画分支已静态核对。 |
| 完整性 | S | T1通过真实窗口中间尺寸证据，T2通过现有入口与截图和未改业务动作核对。 | 未实测所有显示器配置和系统减少动态效果偏好，已列为非核心边界限制。 |

## Result

- T1: 最终Debug产物四组真实窗口采样确认尺寸过渡：About447→Basic1321及反向分别32/23个不同高度；Category752→Tag648及反向11/3个不同高度。宽度均600，顶边y均49。小屏长页上限933且可滚动到底部。证据见 evidence/animation-summary.json、四份CSV、small-screen-sizes.json、scroll-boundaries.json。
- T2: 最终实际窗口保留五个顶部标签、普通设置左对齐及About居中，截图见 evidence/basic.png、organization.png、tags.png、ai.png、advanced.png、about.png；改动不改变业务绑定、权限条件或更新动作。Debug构建及空白检查通过，未运行测试套件或执行真实管理写操作。
- Review gate: Passed — 独立只读Reviewer run ea4ad35f-1459-4ce8-ac82-ab47a86b0308 未发现confirmed finding或Target阻断风险，反馈已保存round-01。主会话check-evidence验证26个快照文件匹配，补齐Reviewer自身无法执行的哈希绑定检查。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 涉及SwiftUI内容测量、偏好聚合和原生窗口动画的反馈关系及屏幕边界，需要独立检查。
- Snapshot: snapshot:tasks/artifacts/animate-settings-tab-height/evidence/4c2355e9ca7b8ea5e3a512ff957ae802d3a8726ec6366c090a5fec6d6c671e9b.json#4c2355e9ca7b8ea5e3a512ff957ae802d3a8726ec6366c090a5fec6d6c671e9b
- Evidence: Result T1/T2、Execution Log 003及最终构建和真实窗口采样。
- Task fingerprint: 2e7cc56c2c075ab2d7427d2a64f4ff60b4003087af40cc04fddcfc7b3db162bc

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/animate-settings-tab-height/reviews/round-01.md) | snapshot:tasks/artifacts/animate-settings-tab-height/evidence/4c2355e9ca7b8ea5e3a512ff957ae802d3a8726ec6366c090a5fec6d6c671e9b.json#4c2355e9ca7b8ea5e3a512ff957ae802d3a8726ec6366c090a5fec6d6c671e9b | no blocking findings | 7218d9148bf975db47e6d2f2016a9f8f7677a7e8931f96de859fcc837f604b71 |

## Verification

- Passed: 最终源码Swift语法与空白检查通过；check-evidence再次确认26文件快照及独立审查报告匹配。构建、真实双向窗口高度动画、固定宽度顶边、小屏高度上限与底部滚动证据仍有效；Self Assessment无需修改。未运行测试套件，Tag→Category采样不能证明逐帧流畅度，Reduce Motion未运行切换验证。
