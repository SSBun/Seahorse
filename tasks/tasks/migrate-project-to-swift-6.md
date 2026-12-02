# 将整个项目迁移到 Swift 6

| Field | Value |
| --- | --- |
| Status | In Progress (2026-12-02 15:38) |
| Artifacts | [Artifacts](../artifacts/migrate-project-to-swift-6/) |
| Kind | Task |

## Target

- [ ] T1: 项目所有自有 Swift target 使用 Swift 6 语言模式，所需源码与依赖兼容性修改完成
- [ ] T2: 项目在 Swift 6 模式下构建通过，主要功能完成适当验证，验证限制明确记录
- [ ] T3: README 各语言版本及相关项目文档准确反映 Swift 6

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
