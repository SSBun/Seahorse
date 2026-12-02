# 调整设置页分组

| Field | Value |
| --- | --- |
| Status | Completed (2026-11-23 13:53) |
| Kind | Task |

## Target
- [x] T1: MCP 配置从「基本」移到「AI」标签页。
- [x] T2: 设置页中同一用途的选项相邻展示，现有选项仍可使用。

## Execution Log

- 已移动现有 SwiftUI 设置区块。macOS Debug 构建及 `git diff --check` 通过。

## Task Summary

- AI 标签页包含 MCP 区块，解析语言与自动解析、补充指令相邻。高级标签页将辅助功能权限说明放在复制检测之后。

## Self Assessment

- 简洁性 S。复用现有控件和区块。
- 稳定性 A。macOS Debug 构建通过，未运行单元测试或进行窗口交互验证。
- 完整性 A。已检查设置入口及区块顺序，未验证运行时显示。

## Result

- T1: 设置入口加载 AISettingsView，MCP 区块仅在 AI 标签页引用。
- T2: AI 解析选项相邻，权限说明紧随复制检测。现有绑定沿用，macOS Debug 构建通过。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 仅调整现有设置区块的位置。
- Snapshot: 8206b8a188b3d509018b951f07c01a42eeb325c5c456db861330dc3247326b72
- Evidence: 检查设置入口、三个视图的差异以及 macOS Debug 构建结果。
- Result clarity: 标签页归属及区块顺序可直接检查。
- Bounded impact: 影响范围为 macOS 设置页的三个视图。
- Low risk: 沿用现有控件、绑定及设置服务。
- Sufficient verification: macOS Debug 构建成功，静态检查区块顺序。
- Task fingerprint: 60d9898cbe423c2777ff70a7c71d6280bf385e714266b9ad40dab4cc32ed1a38

## Verification

- Passed: git diff --check 通过，macOS Debug 构建通过。未运行单元测试或验证窗口交互。
