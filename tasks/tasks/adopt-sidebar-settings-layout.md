# 设置页改用左右双栏并居中关于内容

| Field | Value |
| --- | --- |
| Status | In Progress (2026-12-02 15:52) |
| Artifacts | [Artifacts](../artifacts/adopt-sidebar-settings-layout/) |
| Kind | Task |

## Target

- [ ] T1: 设置窗口采用左侧分类导航与右侧内容区，能够切换基础、分类与标签、AI、高级和关于页面。
- [ ] T2: About 页的图标、应用名、版本、GitHub 链接和更新入口在右侧内容区居中排列。
- [ ] T3: 保留已有设置、分类标签管理和更新功能，其余设置内容保持左对齐。

## Plan

1. 改用原生侧栏与内容区，保留现有设置页入口。
2. 居中关于内容并适应窗口尺寸。
3. 构建运行，检查五个导航项、管理切换、关于布局和更新入口，保存显示证据。

## Execution Log

### 001 — 双栏与居中布局已实现，等待构建验证

用户已确认目标。读取 OpenAI swiftui-patterns 的 settings 与 split-inspectors 指南，采用 NavigationSplitView 和原生 sidebar List，右侧复用现有页面。关于内容以可滚动容器在右栏水平和垂直居中，保留原版本、链接和更新动作。仅修改 SettingsView 和 AboutSettingsView。工作区同时存在 Swift 6 迁移及赞助移除等其他改动；本任务保留这些内容，不接管其实现。首次构建调用超过工具 60 秒时限，未得出构建失败结论，已重新启动后台构建。

### 002 — 初次界面验证与窗口缩放修正

Debug 构建通过，已在本任务构建中观察五个侧栏导航项和关于页居中布局；分类标签切换可用。尝试缩小窗口时，实际窗口仍为 900×648，未将工具返回的不确定状态误报为缩放成功。Settings scene 默认仍限制窗口尺寸，因此补充原生 contentMinSize 可调整窗口行为；本任务变更范围扩为设置根视图、关于视图及 Settings scene 的一行窗口配置。新的 Debug 构建已通过，待重新启动验证最终版本。并行 Swift 6 任务另有应用实例，所有界面操作通过本任务的窗口或 PID 定位，不终止另一实例。
