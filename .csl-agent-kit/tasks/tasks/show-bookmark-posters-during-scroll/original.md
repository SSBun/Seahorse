# 滚动中显示书签海报

| Field | Value |
| --- | --- |
| Status | Completed (2026-11-30 20:58) |
| Artifacts | [Artifacts](../artifacts/show-bookmark-posters-during-scroll/) |
| Kind | Task |

## Target
- [x] T1: macOS 书签网格中，新进入视野且有海报的卡片在拖动和惯性滚动期间可以开始加载并显示图片，不依赖停滚。
- [x] T2: 用同一套滚动场景复测滚动中画面出现的海报、缓存加载结果和画面更新间隔，报告实际效果。

## Execution Log

### 001 — 解除网格书签的停滚限制

网格只对书签卡片放开 `allowsImageLoading`。本地和远程书签海报异步读取 Kingfisher 磁盘缓存。沿用原有按需加载、缓存和离场取消。独立实验 Release 构建成功。

复用 418 条书签、五列和约 4 秒的滚动轨迹。两版在滚动约 2.49 秒时各捕获一帧，均包含编号 126 至 150 的卡片。原版海报显示 0 张，改动版 21 张，另外 4 张书签的夹具没有海报。正式对照使用不写截图的采集器，按滚动位移和阶段核对。

### 002 — 对照显示收益和滚动开销

首轮五组中，一组原版的滚动日志在结束前分段，按同一规则整组排除。其余四组两版均有 205 次入场，位移相差不超过 80 点。滚动期间完成海报加载的中位数是 0 → 176，P95 画面更新间隔是 54.96 → 59.79 毫秒，超过 50 毫秒的间隔次数是 8 → 16。在隔离副本里增加 Kingfisher 后台解码选项进行单独对照。

合成惯性滚轮事件的试跑只触发了交互和空闲阶段，未送达惯性阶段。从源码确认书签允许加载的条件恒真，随后单独用本地文件实拍核对实际渲染。

### 003 — 采纳后台解码并复核最终构建

三组轮换实验中，原版、仅异步读盘版、后台解码版的滚动中完成次数中位数为 0、176、176。P95 分别为 52.56、70.62、65.72 毫秒。超过 50 毫秒的间隔次数分别为 10、18、17，后台解码在三组中的该计数均低于仅异步读盘版。最终采用后台解码。最终 Release 构建和工作区变更的两份界面源码一致。最终版在尚未停滚时的截图中同时显示了本地和远程海报。测试未覆盖真实触控板的惯性阶段，未运行项目测试套件。详见[对照报告](../artifacts/show-bookmark-posters-during-scroll/reports/poster-scroll-comparison.md)。

## Task Summary

**macOS 书签网格**。[视图组件](../../Seahorse/Views/)中的网格向书签卡片持续允许加载，并在 Kingfisher 的两条海报路径启用异步磁盘缓存读取及后台解码。

**性能验证**。[任务产物](../artifacts/show-bookmark-posters-during-scroll/)包含两轮对照数据、原始日志、采集时间戳和滚动中截图。

## Self Assessment

| 维度 | 等级 | 依据 | 局限 |
| --- | --- | --- | --- |
| 简洁性 | S | 复用现有 Kingfisher 调度和原有卡片入口，以三个配置点覆盖行为。 | 无需新增产品组件。 |
| 稳定性 | A | 三组最终对照无加载失败，实拍显示本地及远程海报。通过书签类型分支保留其他素材的加载条件。 | 该场景画面更新间隔比原版长，真实触控板惯性未实测。 |
| 完整性 | A | 已交付滚动中加载、实际截图和前后数据，代码条件覆盖所有滚动阶段。 | 确认惯性阶段依赖源路径，合成事件未复现该阶段。 |

## Result

- T1: 网格书签从入场起可加载海报。最终 Release 构建的两张滚动中截图已验证本地和远程海报。惯性阶段共用加载逻辑，合成输入未触发真实惯性。
- T2: 四组首轮和三组后台解码前后对照已保留并复算。最终同轮原版到改动版的滚动中完成次数中位数为 0 到 176，P95 为 52.56 到 65.72 毫秒，超过 50 毫秒的间隔为 10 到 17 次。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 仅修改书签海报的网格入口及现有 Kingfisher 选项，行为范围明确。
- Snapshot: snapshot:tasks/artifacts/show-bookmark-posters-during-scroll/evidence/c2e1a29a72840127c6d82ed7cd949dfdada58e0fbaa6fe556636970b0038a101.json#c2e1a29a72840127c6d82ed7cd949dfdada58e0fbaa6fe556636970b0038a101
- Evidence: 两轮对照见实验报告和 CSV，截帧时间戳介于同次滚动开始与结束之间。
- Result clarity: 新书签海报在拖动和惯性阶段都允许加载，无需等待滚动停止。
- Bounded impact: 书签类型分支与普通图片和列表原有入口分离。本地及远程书签海报共用既有缓存、尺寸及分支。
- Low risk: 局部可撤销的加载时机变更，保留原离场取消和缓存配置，滚动开销的可见代价已量化。
- Sufficient verification: 最终 Release 构建对应源码逐字节核对。本地和远程海报录屏帧带时间戳，原始数据重新汇总一致。
- Task fingerprint: 12b8c57dd3950ba4509239cf3928cb31b5e1c8977e9b9a99938b162d7f685cb8

## Verification

- Passed: 复核最终构建源码、对照 CSV 逐行与原始日志、两张最终截图以及 git diff --check。已披露惯性阶段和长间隔限制。
