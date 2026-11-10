修复已连接 Codex 时，自动解析和批量书签 AI 解析仍使用旧 API 配置而失败的问题。解析现使用设置中所选 Provider 的授权和模型；Codex 使用 OAuth，不再要求旧 API Key。保留现有结构化解析结果及其他 Provider 支持。

- 版本：1.15.1，构建号 16。
- 系统：macOS 15.2 或更高版本，Apple Silicon（arm64）。
- 校验：Release 构建、DMG 完整性、代码签名和 Sparkle 更新签名验证通过。
- 分发限制：使用 Apple Development 签名，保留 get-task-allow，未完成 Apple 公证。首次打开可能被系统拦截。
- 验证限制：本次未运行测试套件，未验证真实 Codex／Claude 服务响应或应用内重试。
- 依赖状态：Helper 生产依赖当前审计报告 1 项 Critical、5 项 High、3 项 Moderate，本补丁未升级相关依赖。

下载 DMG 后，将 Seahorse 拖到 Applications，并在启动新版本后重试失败的书签。
