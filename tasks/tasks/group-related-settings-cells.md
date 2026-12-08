# 设置项改为相关选项分区卡片

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 20:33) |
| Artifacts | [Artifacts](../artifacts/group-related-settings-cells/) |
| Kind | Task |

## Target
- [x] T1: 设置页将相关选项放入同一分区卡片，组内使用清晰行布局与分隔，组间留白，整体效果参照用户提供的macOS系统设置截图。
- [x] T2: 保留顶部标签、普通控件左对齐、About居中、自动高度动画与800pt最大窗口高度，现有设置功能不变。

## Plan

1. 将基础、AI、高级和分类标签管理页的相关选项组合为统一分区卡片。
2. 使用同一分组背景、圆角、内容边距和组内分隔，保留原操作和绑定。
3. 构建并查看明暗外观、所有入口和滚动边界，复核自动高度及800pt上限。

## Execution Log

### 001 — 分区布局接入

已新增统一 SettingsSection 展示组件。基础页将语言与启动放在通用组，外观与卡片选项合组，资料库路径与导入导出合组，云同步独立；AI将Provider、图片、解析选项与MCP分组；高级将复制检测与权限说明合组、保存行为合组；分类标签分别采用编辑与已有条目两张卡片。Provider组去除内嵌重复卡片，改用行分隔。只调整视图展示与间距，未改状态绑定、权限条件、操作实现或导航。任务开始时源文件已含前置任务改动，已单独保存本次起点以生成任务差异。构建进行中，实际显示待验证。

### 002 — 明暗外观与交互验证完成

最终 Debug 构建通过（24.249秒），已启动本任务产物，逐页查看基础、分类、标签、AI、高级与About。深色及浅色分组背景、分隔和控件排版已实拍；随后恢复System外观。Basic/AI/Advanced均800pt、Category759pt、Tag655pt、About447pt，宽度均600pt。长页滚动后Export、Force Restart及通知开关均可见，未触发这些操作。About→Basic采样出现18个不同高度且最大800pt，证明自动高度动画保留。

辅助功能直接设置分类草稿值未能验证SwiftUI状态提交，语义type被工具策略拒绝；未改用物理输入，已清空原生字段，未创建分类。分类添加回调和绑定未改，此项不记为真实编辑或增删通过。对照任务开始副本，7个视图的事件/业务辅助方法后缀完全一致；展示部分的原操作闭包保留。语法及空白检查通过，未运行测试套件。

## Task Summary

**设置分区组件与内容页**：[设置组件](../../Seahorse/Views/Settings/)新增统一圆角卡片组件，按通用、外观、资料、云同步、Provider、图片生成、解析、MCP和保存行为组合相关选项，统一内边距与分隔，移除Provider重复嵌套卡片。

**分类与标签管理布局**：[管理组件](../../Seahorse/Views/Management/)将编辑选项和已有条目列表分别放入分区卡片，保留原表单操作、排序及删除处理。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 共用一个小型展示组件，复用现有页面、控件和业务处理；只改布局与排版。 | 未新增依赖或修改导航。 |
| 稳定性 | A | 最终Debug构建通过，逐页切换、明暗外观、长页底部入口与高度动画已实测；原事件/服务方法后缀对照一致。 | 未运行测试套件，未执行真实管理写操作；辅助功能输入未验证SwiftUI提交，已清空草稿。 |
| 完整性 | S | 相关选项已按要求分组，截图确认样式，顶部标签、About居中、左对齐及800pt上限均保留。 | 没有发现影响本次展示目标的缺项；未将真实增删记为已验证。 |

## Result

- T1: 最终产物逐页实拍确认基础、AI、高级、分类标签采用相关选项分区卡片，组内细分隔、组间留白；深浅外观均已查看。见evidence下*-dark.png、*-light.png与task-source.diff。
- T2: 顶部五标签及About居中保留，普通控件左对齐；Basic/AI/Advanced800pt、Category759pt、Tag655pt、About447pt，宽600。About→Basic采样18个不同高度且最大800，长页底部控件可滚动访问。事件/服务方法与任务起点对照保持不变，System外观已恢复。见window-sizes.json、layout-checks.json、height-animation.csv。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 仅新增统一展示容器并重组现有视图，未新增业务状态、修改权限或数据处理。
- Snapshot: snapshot:tasks/artifacts/group-related-settings-cells/evidence/3e26c2ed0776341133669feb9f21bf4630407000e382dc82bd44f57b4b3d783c.json#3e26c2ed0776341133669feb9f21bf4630407000e382dc82bd44f57b4b3d783c
- Evidence: Execution Log 002、Self Assessment、任务开始对照diff、最终构建与窗口证据。
- Result clarity: 用户确认相关选项分组卡片、组内分隔和保留既有窗口行为，实际截图可直接核对。
- Bounded impact: 变更限于展示组件及七个直接设置子视图，原绑定、事件与业务方法保持原调用。
- Low risk: 可逆的展示布局与样式调整，不新增数据写入、网络授权或依赖。
- Sufficient verification: 最终Debug构建、语法及空白检查通过；实际逐页查看深浅外观、滚动边界、顶部导航与窗口高度动画。未运行测试套件或真实管理写操作，输入提交未验证。
- Task fingerprint: 7a6a78af075d43af4bda88f6d1e4763e1c0cef01f349f0767ba3926623f2a5f7

## Verification

- Passed: 当前源码语法和空白检查通过；当前产物已实测分组样式、800pt上限和动画，所有证据与源码快照绑定，自评仍适用。
