# 移除 Seahorse 的 Firebase 支持

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-10 14:07) |
| Kind | Task |

## Target
- [x] T1: 移除当前 Seahorse 应用的 Firebase 登录、云同步入口和专属实现、依赖与构建配置。
- [x] T2: 保留现有资料库和非 Firebase 功能，不修改远端 Firebase 项目或数据；核对现有应用构建及 Firebase 引用。
- [x] T3: 同步更新十种语言的主 README，说明当前源码移除 Firebase，并指明仍可使用所选存储位置及完整导出与恢复。

## Execution Log

### 001

用户确认移除应用集成与保留资料库的范围，并明确要求同步 README。源码检查发现设置视图只实现 Firebase 登录，Firestore 仅作为工程依赖和仓库规则存在。已删除设置入口、专属视图与文案、Xcode 依赖和仓库内 Firestore 规则。Xcode 重新解析后保留七个原版本依赖。十种语言均在数据配置章节补充了当前源码状态。

### 002

macOS 与 iOS 模拟器 Debug 构建通过。macOS 增量构建产物目录中存在旧 Firebase 文件，已用独立 DerivedData 重建并核对新包。两个平台的构建产物均无 Firebase、Firestore 或 GoogleService-Info 文件。受影响路径的空白检查通过。未启动应用或运行测试。

## Task Summary

从设置界面和 Xcode 工程移除 Firebase 入口和依赖。删除仓库中不再使用的 Firestore 规则及设置文案，保留原资料库和其他存储与备份链路。十种语言的主 README 已同步。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| 简洁性 | S | 删除专属组件和依赖，Xcode 自动生成锁文件，仅为各 README 补一段说明。 | 此次仅处理当前应用集成。 |
| 稳定性 | A | 两个平台均构建成功，产物无相关文件，保留的七个锁定依赖完全一致。 | 未启动 UI 或用真实资料库验证，相关结论基于源代码和构建。 |
| 完整性 | S | 设置入口、认证实现、依赖、规则及专属文案已处理，十份 README 已核对。 | 未验证 GitHub 渲染，更新为原章节中的纯文本段落。 |

## Result

- T1: 设置入口、认证视图、Firestore 规则及 SDK 引用均已移除，新应用包无 Firebase 相关文件。
- T2: 未操作真实资料库或远端项目，剩余七项依赖保持原版本；macOS 与 iOS 模拟器 Debug 构建通过。
- T3: 十种语言主 README 均已更新当前源码状态及存储、导出和恢复说明。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 只删除隔离的认证设置组件及专属依赖，且同步文档，现有存储实现不涉及变更。
- Snapshot: diff-sha256:addc0aae75c16b4389f974a85d7e314393e3fbd3528028e2aa03767771b553ad
- Evidence: Execution Log 001–002，macOS 独立 DerivedData 和 iOS 模拟器的实际 App 包扫描。
- Result clarity: 范围和十份 README 更新已由用户确认。
- Bounded impact: 影响 Firebase 专属设置与 Xcode 依赖，其他锁定依赖保持一致。
- Low risk: 可逆本地移除，现有资料库格式、文件和远端数据无写操作。
- Sufficient verification: 两个 Debug 构建通过，核对运行代码和产物没有 Firebase，检查 README 一致性。
- Task fingerprint: 45893447901c63bcf5080820c89a91ae8527e107aa4552976619366e745cfb3d

## Verification

- Passed: 锁定依赖内容比较、pbxproj 校验、两个 App 包扫描和限定文件 diff --check 通过。未启动 GUI 或运行测试。
