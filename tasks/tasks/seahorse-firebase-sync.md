# 接入 Seahorse Firebase 云同步

| Field | Value |
| --- | --- |
| Status | In Progress (2026-11-23 12:57) |
| Kind | Task |

## Target

- [ ] T1: Seahorse macOS 客户端提供可选的 Firebase 同步服务，通过 Firebase Authentication 登录，通过 Cloud Firestore 同步书签条目信息。现有存储位置方式仍可使用。
- [ ] T2: 使用合成书签验证同账号跨 Mac 同步、账号隔离、离线保存与恢复联网后继续同步。
- [ ] T3: 首次启用时由用户主动将现有书签条目信息导入当前 Firebase 账号，并保留原资料库。

## Execution Log

- 用户已确认 Firebase 是额外的同步选项。已定位基本设置的存储位置入口与 `DataStorage` → `JSONStorage` 数据路径。图片资料可引用本机文件，图片跨设备可用需单独约定文件传输。工程 Bundle ID 为 `com.csl.cool.Seahorse`，macOS 构建目标为 15.2。工作区扫描未找到 Firebase 客户端配置文件。
- 用户确认首版仅同步书签条目信息。已草拟 `firestore.rules`，按账号 UID 隔离书签并校验字段和递增版本。规则尚未部署或通过模拟器验证。客户端尚未接入。
- 用户授权新建项目。Firebase 控制台确认 `seahorse-289b2` 已创建，使用 Spark，应用 `com.csl.cool.Seahorse` 已注册。已关闭 Gemini 与 Analytics 选项。配置下载未产生可保存的文件。
- 用户授权香港地区。已创建 Firestore `(default)`，并在 Google Cloud 控制台核实地区为 `asia-east2`、标准版、Firestore 原生模式。创建时选择生产模式的默认拒绝规则，未启用定期备份。
- 已在 Seahorse macOS 工程接入 FirebaseAuth 和 FirebaseFirestore 的 SwiftPM 依赖。Xcode 已解析锁文件，macOS Debug 构建通过。下载目录现有 Firebase 配置的项目 ID 和 Bundle ID 属于 Word Atlas，不能用于 Seahorse。Seahorse 的应用配置仍未取得，客户端设置与同步逻辑尚未交付。
- 已在「设置 → 基本」接入 Firebase 登录入口。配置文件存在且项目和 Bundle ID 匹配时才初始化 Firebase。macOS Debug 构建通过，未运行测试套件。已自行重试控制台下载，浏览器未交付配置文件。登录运行时、书签同步及规则还未验证。
