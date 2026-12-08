# 移除类型筛选二级菜单

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-07 19:41) |
| Artifacts | [Artifacts](../artifacts/flatten-kind-filter-menu/) |
| Kind | Task |

## Target
- [x] T1: 点击工具栏类型筛选按钮直接显示全部、书签、图片、笔记选项，移除Kind二级菜单并保留筛选和选中状态行为

## Scope

仅调整macOS主工具栏类型筛选菜单的层级，保留原筛选绑定、选中状态、本地化及其他工具栏控件。不运行测试套件，不提交推送。

## Plan

1. 确认实际工具栏入口及筛选绑定。
2. 使用SwiftUI原生inline Picker消除菜单嵌套。
3. 构建并核对改动边界，记录验证限制。

## Decisions

用户已确认点击类型按钮直接显示四类选项的范围。

## Execution Log

### 001 — 定位及最小修改

实际入口为ContentView的primaryAction工具栏：Menu内部的Picker("Kind")使用默认样式，类型选择由AppStorage selectedItemKind绑定selectedKind，经collectionSearchKind和applyKindFilter消费，并在回收站传入selectedKind。本次仅新增.pickerStyle(.inline)，由系统将选项内联到外层菜单；选中标记由原Picker继续管理。修改前ContentView已有其他未提交变更，已保存操作前快照并证明除新增样式行外其他字节完全一致。

### 002 — 验证结果

Debug构建通过，日志包含BUILD SUCCEEDED，耗时25.561秒。实际修改仅一行pickerStyle(.inline)，操作前后逐字节差异核对及git diff --check通过；All、Bookmark、Image、Note的五语翻译均保留且完整。未启动新应用或实际点击新菜单，菜单内联效果依据原生SwiftUI inline Picker语义与构建确认，未声称已完成GUI实测。未运行测试套件、提交或推送。

## Task Summary

**主工具栏类型筛选**：[ContentView](../../Seahorse/ContentView.swift) 为Menu内的类型Picker设置原生inline样式，移除默认Picker产生的Kind二级菜单；保持选项来源、selectedKind绑定、tag、选中标记和本地化。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 一行原生Picker样式解决层级问题，无额外控件或状态。 | 无已知不必要结构。 |
| 稳定性 | A | Debug构建和逐字节变更边界核对通过，原筛选、选项和选中绑定完全未变。 | 未操作新版本实际菜单，系统呈现未目视检查。 |
| 完整性 | A | 内联样式应用于实际主工具栏Picker，四类选项及五语文案保留。 | 本次未进行GUI点击验证。 |

## Result

- T1: 实际主工具栏Kind Picker设置inline样式，四个选项直接内联外层Menu；其余操作前源码逐字节未变，保留筛选、选中绑定与五语本地化。Debug构建通过，未做GUI点击验证。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 单行原生样式调整，没有筛选逻辑或状态变更。
- Snapshot: tasks/artifacts/flatten-kind-filter-menu/evidence/manifest.json
- Evidence: tasks/artifacts/flatten-kind-filter-menu/evidence/build.log; tasks/artifacts/flatten-kind-filter-menu/evidence/source-checks.log
- Result clarity: 点击类型菜单直接列出四种类型的目标和保留条件均明确。
- Bounded impact: 实际主工具栏唯一Kind Picker的样式调整，原绑定和消费筛选路径不变。
- Low risk: 原生局部菜单呈现调整，可直接回退，不影响持久化值、权限、数据或外部行为。
- Sufficient verification: 完整Debug构建通过，逐字节证明仅新增inline样式行，四类选项五语保留，空白检查通过；未实测GUI呈现已记录。
- Task fingerprint: c19265da8b1ba5aad53c08e58a82a0a30296814751fdb505bb8dbcdb2cfaa083

## Verification

- Passed: 最终源码与操作前仅一行差异，构建成功标记存在，证据SHA-256一致，自评与最终观察一致。
