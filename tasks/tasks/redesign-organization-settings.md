# 重新设计分类与标签设置布局

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-03 14:25) |
| Artifacts | [Artifacts](../artifacts/redesign-organization-settings/) |
| Kind | Task |

## Target
- [x] T1: 分类和标签管理采用清晰紧凑的布局，已有条目成为主要浏览区域
- [x] T2: 分类和标签页面消除内外嵌套滚动造成的手势竞争，保留新增、编辑、删除和排序能力
- [x] T3: 参考 shadcn/ui 的紧凑视觉，固定切换栏和搜索框，列表在有限高度内滚动，新增与编辑使用弹窗；保留其他设置页与窗口高度调整能力

## Plan

1. 重构分类与标签页为固定工具栏、搜索框和单一受约束列表，保留现有数据操作入口。
2. 用弹窗承载新增和编辑，验证搜索、默认分类保护、排序及取消行为。
3. 构建并检查实际界面、深浅外观和滚动边界，完成独立只读审查及最终核对。

## Execution Log

### 001 — 确认布局目标

用户确认参考 shadcn/ui 的 Tabs、Scroll Area、Dialog 设计：固定工具栏与搜索框、有限列表视口、弹窗编辑。当前源码为两个管理页各自的 ScrollView 包含 List，组织页保留两个子页并按选择隐藏。工作区有大量其他任务改动，包括本次涉及的三个源文件；以执行开始时的内容为基线，仅调整管理页相关布局。现有存储层的增删改和排序接口继续复用。

### 002 — 完成实现与界面自查

三个视图已改为受约束列表与 sheet(item:) 弹窗。界面自查发现并修正首次编辑时显示新增按钮的状态快照问题。完整 Debug 最终构建通过；初次构建曾受并行本地化改动阻塞，本任务未修改其文件。使用当前管理源代码与项目内存数据库的隔离预览验证大量条目、深浅外观、搜索、语义滚动、分类新增与重复校验、标签编辑删除、取消草稿及顶部设置标签保留。证据与预览边界见 [验证记录](../artifacts/redesign-organization-settings/evidence/verification.md)。没有运行单元测试、真实磁盘写入或物理拖拽手势验证。

### 003 — 关联本地化辅助函数更新

首轮独立审查无 finding，但随后机械快照校验发现其他会话更新了 LocalizationHelper.swift，因此未采纳首轮为终态审查。当前 Category.displayTitle 的 All Bookmarks、Favorites、None→Unclassified 和自定义名称原文映射保持一致，改为共用 localizationKey 并新增 displayName(locale:)。本次三个布局文件及其证据字节未变。重新构建并按当前关联文件快照安排新一轮只读检查；首轮报告保留并标记为漂移失效。

## Task Summary

**分类与标签管理**：[管理视图](../../Seahorse/Views/Management/)改为固定搜索框和有限列表视口，行内操作统一为菜单，新增与编辑改用弹窗；保留原有数据操作、默认分类保护和排序入口。

**组织设置布局**：[设置视图](../../Seahorse/Views/Settings/)新增固定切换／新增工具栏，以及两页共享的轻量列表外观和弹窗表单。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 删除两个嵌套 ScrollView 与常驻大表单；仅三源文件，用共享列表面板与编辑表单复用布局，未增加依赖。 | 未发现本范围内额外抽象或不必要改动。 |
| 稳定性 | A | 最终完整 Debug 构建通过；隔离原生界面验证首开编辑、重复校验、取消、更新、删除确认；搜索排序采用双重限制。 | 未实测磁盘写入、物理拖拽及惯性；数据操作接口未改，预览依赖已有 Debug 模块，见验证记录。 |
| 完整性 | A | 有限列表、固定工具栏与搜索、弹窗编辑和其他设置导航保留均有源码与界面证据。 | 未运行测试套件及全部语言／显示器组合；独立审查与最终快照核对由各自记录提供，本表不替代完成门禁。 |

## Result

- T1: 当前三视图完整 Debug 构建通过；164分类与160标签隔离原生预览显示受约束列表、轻量行与操作菜单。见 evidence/verification.md、settings-categories-dark.png、categories-light.png。
- T2: 两页均移除外层 ScrollView，仅 List 负责滚动；已观察语义滚动、分类新增重复保护、标签编辑删除、取消重置。排序复用原接口并禁止筛选时移动，物理拖拽及惯性未测。见 evidence/verification.md。
- T3: 参考官方 Tabs/Scroll Area/Dialog；固定切换和新增栏、搜索框、有限视口及弹窗，实际 Settings scene 中保留顶部五标签与尺寸桥接。未改其他设置页或高度桥接。详见 evidence/verification.md 与 task-source.diff。
- Review gate: Passed — 独立只读审查 round-02 Findings none，无 Target 阻断风险；主会话返回后 check-evidence verified，32文件与新快照一致，关联本地化接口复查完毕。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 界面布局与弹窗状态重构；关联本地化函数更新后刷新审查快照。
- Snapshot: snapshot:tasks/artifacts/redesign-organization-settings/evidence/e71640752dc3ebc5c7013fab8614c85a3e9e2882b19d813126c0a6ef062441e8.json#e71640752dc3ebc5c7013fab8614c85a3e9e2882b19d813126c0a6ef062441e8
- Evidence: T1-T3 证据及 verification.md；当前关联辅助函数复查、再次完整 Debug 构建通过。
- Task fingerprint: 5fde0e5b74e6910bda73ca66538e3926f15ab3df9265a2cb009d8410005f2aeb
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/redesign-organization-settings/reviews/round-01.md) | snapshot:tasks/artifacts/redesign-organization-settings/evidence/333872232c9b30a1c98c6a3b5b8e9b89f3d8cb00430279490f0f77cee138ef51.json#333872232c9b30a1c98c6a3b5b8e9b89f3d8cb00430279490f0f77cee138ef51 | invalidated by drift | d2f052e40920ef07e3f34f49b4b02369769ff1a2625f782e5a4caeb0e0da1bea |
| 02 | [Round 02](../artifacts/redesign-organization-settings/reviews/round-02.md) | snapshot:tasks/artifacts/redesign-organization-settings/evidence/e71640752dc3ebc5c7013fab8614c85a3e9e2882b19d813126c0a6ef062441e8.json#e71640752dc3ebc5c7013fab8614c85a3e9e2882b19d813126c0a6ef062441e8 | no blocking findings | ff8fb7ae320b036bd2330428e68c6369667083c84f8fd9b6d6e23ceda547fe68 |

## Verification

- Passed: 交付前当前32文件快照及两轮审查报告机械校验通过，三个任务源文件空白检查通过；T1-T3 界面证据及最新完整 Debug 构建成功仍适用。独立 round-02 无 finding，已复核自评无新缺口；未运行测试，物理拖拽惯性及真实磁盘写入未实测。
