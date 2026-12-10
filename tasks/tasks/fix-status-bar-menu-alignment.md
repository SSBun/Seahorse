# 修正菜单栏右键菜单的文字对齐

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-10 14:33) |
| Kind | Task |

## Target
- [x] T1: 右键点击 Seahorse 菜单栏图标时，所有菜单项标题从同一列开始，包含解析运行时的进度项。
- [x] T2: 保留菜单动作、快捷键、分组和状态，构建并验证实际菜单的对齐。

## Execution Log

### 001

macOS 26 AppKit 为带系统设置图标的分组单独预留图标列。为其他菜单项预留同宽的透明图标列后，使用从实际源码提取菜单方法的原生状态栏程序复现并验证。修复前标题相差约 40 个截图像素，修复后空闲与解析中两种状态的标题均对齐。主应用 Debug 构建通过。未替换正在运行的 Seahorse，也未运行单元测试。

## Task Summary

为 macOS 26 的每个菜单组预留相同的图标列，保留设置图标和原本的菜单导航行为。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 只增加原生菜单布局设置。 | 仅对 macOS 26 及以上启用。 |
| 稳定性 | A | Debug 构建和原生菜单两种状态均通过。 | 未在已安装应用中验证右键事件，只验证其调用的原生菜单方法。 |
| 完整性 | A | 菜单标题、解析进度项、快捷键及分组均已核对。 | 未运行单元测试。 |

## Result

- T1: 原生状态栏探针使用实际菜单方法，修复后空闲和解析中所有标题起点一致。
- T2: Debug 构建和 git diff --check 通过，验证截图保留快捷键、分组和设置图标，源码中动作未改。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 只调整原生菜单图标列。
- Snapshot: git-blob:a4434d32ad59b105a47a715a2f03e5c171044919
- Evidence: Execution Log 001，原生菜单修复前后对照与 Debug 构建。
- Result clarity: 用户以两张截图指出标题错位。
- Bounded impact: 局限 macOS 26 及以上的右键菜单标题布局。
- Low risk: 只分配透明图像，保留原动作和持久化路径。
- Sufficient verification: 使用实际菜单方法进行原生截图验证，并检查空闲和运行状态。
- Task fingerprint: 3699aac0d18178c2868000bf2f9d3477ec1a9e3207224172c42b2ac8447834b4

## Verification

- Passed: macOS Debug 构建通过，菜单对照与工作区空白检查通过，未运行测试套件。
