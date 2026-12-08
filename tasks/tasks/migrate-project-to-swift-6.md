# 将整个项目迁移到 Swift 6

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-02 16:15) |
| Artifacts | [Artifacts](../artifacts/migrate-project-to-swift-6/) |
| Kind | Task |

## Target
- [x] T1: 项目所有自有 Swift target 使用 Swift 6 语言模式，所需源码与依赖兼容性修改完成
- [x] T2: 项目在 Swift 6 模式下构建通过，主要功能完成适当验证，验证限制明确记录
- [x] T3: README 各语言版本及相关项目文档准确反映 Swift 6

## Plan

1. 确认自有 target、工具链和当前 Swift 6 编译诊断。
2. 按状态所有权解决隔离与跨任务传值问题，同步工程和文档。
3. 构建并验证相关入口，记录结果和限制，再评估审查要求。

## Execution Log

### 001 — 开始迁移

用户已确认完整迁移目标。本机工具链为 Apple Swift 6.2.3，工程包含 Seahorse 与 SeahorseTests 两个 target，Debug/Release 均为 Swift 5。工作区已有设置页面相关未提交修改及新文件，属于其他任务，本任务保留；需要修改重叠文件时仅做迁移所需变动。未运行测试。初始诊断构建日志位于 `/tmp/seahorse-swift6/build-01.log`。

### 002 — 并发边界迁移

两个 target 的 Debug/Release 已改为 Swift 6。值模型和跨任务响应显式遵循 Sendable；无可变状态的网络服务和生命周期内不变的路径管理器采用编译器检查的 Sendable。JSONStorage 保留现有双队列同步机制，补充 unchecked Sendable 的同步依据，并要求注入写盘闭包 Sendable。图标缓存改为 actor，通知 delegate 使用不访问 UI 状态的 nonisolated 方法；MCP 连接状态统一由 MainActor 管理，网络回调显式切换。复制检测的 Timer/event tap 保持主 RunLoop 安装并声明同步隔离，辅助功能选项键已用工具链核对实际值。第四轮诊断仅剩 CGEvent 传值与设置页复杂表达式；已修正并开始第五轮，尚未构建通过。首次全局覆盖语言模式的诊断构建在依赖编译前终止，后续改为仅修改自有 target，第三方依赖不强制切换语言模式。

### 003 — 构建与运行验证进展

第七轮 macOS Debug 应用与测试 target 编译通过，仅编译未执行测试；iOS 模拟器 Debug 和 macOS Release 首轮构建通过。进一步核对完整日志发现系统预并发回调仍有 actor 警告，已将粘贴加载后的值转交 MainActor，通知回调捕获可跨线程调用的通知中心，并为 Markdown coordinator 与 XCTest activity 指定主 actor，正在重建。十语 README 徽章与开发说明已同步，最低编译器要求 Swift 6.2 / Xcode 26，CI 改为 macos-15 / Xcode 26.2；Package.resolved 未改。

通过 CFFIXED_USER_HOME 启动本次 Debug 产物，实际资料库在 `/tmp/seahorse-swift6/home/Library/Application Support/Seahorse`。GUI 已新增 `Swift 6 Migration Check`、切换收藏、搜索 Migration 和 NoSuchEntry6；前者显示卡片，后者显示无匹配提示。已从隔离 items.json 读回网址和收藏标记。截图见 [搜索](../artifacts/migrate-project-to-swift-6/evidence/search.png)。正式资料库未用于这些写入。设置与 README 相关其他任务仍并行修改工作区，最终构建与快照需核对当前内容。

### 004 — 最终自查

最终第九轮 Debug build-for-testing、第三轮 Release build、第三轮 iOS Simulator build 均通过，三个日志中的自有源码并发警告数均为零。测试仅编译未执行，签名关闭，未做分发验证。已退出隔离旧进程，启动最新 Debug 产物，读回同一书签与收藏状态，并实际打开 Item Detail，确认网址、标题和 Swift.org 网页。AI、Codex、Firebase、系统通知、双复制及拖放粘贴未做端到端实测；隔离实例 Helper 接口连接失败，元数据请求曾报告网络丢失，不将这些外部集成记为通过。验证摘要在 [记录](../artifacts/migrate-project-to-swift-6/evidence/verification.log)。

并行会话已将本轮源代码包含在 ade6130 及后续提交中，远程 main 只读查询确认为 1d9b3d1；本会话未执行提交或推送。任务相关差异保存在 [迁移差异](../artifacts/migrate-project-to-swift-6/evidence/migration.diff)，其中 README 赞助移除与设置页原有布局改动属于其他任务，独立审查只关注 Swift 迁移变更。Package.resolved 未变化；未新增依赖或降低并发检查级别。

## Task Summary

**工程与 CI**：[工程](../../Seahorse.xcodeproj/)与 [CI](../../.github/workflows/)将应用和测试的 Debug/Release 切换到 Swift 6，并配置 macos-15 / Xcode 26.2。

**模型与服务**：[模型](../../Seahorse/Models/)、[服务](../../Seahorse/Services/)、[数据库](../../Seahorse/Database/)及[存储](../../Seahorse/Storage/)补充可检查的跨任务传值声明，保留串行写盘机制，明确系统回调和 MCP 连接的隔离边界。

**界面与测试辅助代码**：[视图](../../Seahorse/Views/)将图标缓存隔离到 actor，区分后台元数据处理与主线程编辑逻辑，拆分 Provider 视图的复杂表达式；[测试](../../SeahorseTests/)用 Mutex 保护回调和计数器，并标注 XCTest activity 的主 actor。

**开发文档**：[README](../../README.md)、[中文 README](../../README_ZH.md)、[翻译](../../docs/i18n/)和 [AGENTS.md](../../AGENTS.md)同步 Swift 6 徽章与工具链要求。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| 简洁性 | S | 仅调整语言模式与必要隔离边界，复用现有队列，不增加依赖；见迁移差异。 | 未发现必要范围以外的本任务重构。 |
| 稳定性 | A | macOS Debug/Release、测试编译及 iOS 编译通过，无自有代码并发警告；隔离资料库完成增、查、收藏、重开和详情检查。 | 未运行测试或外部集成端到端验证；分发签名、公证未检查。 |
| 完整性 | S | 两个自有 target 的四组配置均为 Swift 6，文档十语一致，当前可执行产物已验证主要本地操作。 | 外部服务和系统权限相关操作仅编译与静态核对，限制已公开记录。 |

## Result

- T1: 两个自有 target 的 Debug/Release 四处 SWIFT_VERSION 均为 6.0；模型、队列存储、网络回调与界面隔离迁移完成；未改依赖锁文件，未降低并发检查。见 evidence/migration.diff 与 verification.log。
- T2: build-09.log TEST BUILD SUCCEEDED、release-03.log BUILD SUCCEEDED、ios-03.log BUILD SUCCEEDED，均无自有源码并发警告；隔离 GUI 验证新增、收藏、搜索命中/无结果、重开持久化和详情。未执行测试、外部集成或分发签名验证；摘要见 tasks/artifacts/migrate-project-to-swift-6/evidence/verification.log。
- T3: 脚本逐一核对十语 README，均含 Swift-6 徽章、Swift 6 alt 文本及 Swift 6.2 / Xcode 26 要求；AGENTS.md 与 CI 工具链同步，git diff --check 和 plutil 配置语法检查通过。
- Review gate: Passed — 独立只读 Reviewer f1ad7ead 第01轮 Findings none；审查后主会话 check-evidence 返回 snapshot verified，43个文件内容与Git身份未漂移，报告摘要和SHA校验通过，已补足Reviewer工具不支持的机械身份核验。外部集成未实测范围按记录保留，不作通过声明。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: Swift 6 全项目迁移涉及主 actor、系统回调、MCP 和存储并发契约，需独立审查
- Snapshot: snapshot:tasks/artifacts/migrate-project-to-swift-6/evidence/fe01dfeec6dde31f55b26f313feed4d4b3dc5ed7d660380b0e63c166bd6f3d67.json#fe01dfeec6dde31f55b26f313feed4d4b3dc5ed7d660380b0e63c166bd6f3d67
- Evidence: 任务 Result T1-T3 与 Self Assessment；evidence/verification.log 记录构建、GUI、自有并发警告和未验证范围
- Task fingerprint: 581eb2532484b74ff4686990ac95e6e45b343d61cd715e234818b8a221d578c6

## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/migrate-project-to-swift-6/reviews/round-01.md) | snapshot:tasks/artifacts/migrate-project-to-swift-6/evidence/fe01dfeec6dde31f55b26f313feed4d4b3dc5ed7d660380b0e63c166bd6f3d67.json#fe01dfeec6dde31f55b26f313feed4d4b3dc5ed7d660380b0e63c166bd6f3d67 | no blocking findings | 09b2c5868318287d456ffef463c1256eb4a212443cab4c29199a3a81bc355e7b |

## Verification

- Passed: 独立审查后43文件快照与报告校验通过，当前工程plutil与任务范围git diff --check通过；重读最终三份日志均构建成功且无自有并发警告，未改动受审源码，GUI与未验证边界同T2；Self Assessment结论保持适用。
