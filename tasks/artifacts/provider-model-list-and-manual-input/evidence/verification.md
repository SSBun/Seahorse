# 模型列表与手动输入验证

## 已实现的路径

设置编辑器保留本地草稿。AI 与图片模型共用可编辑的模型 ID 字段；点击“选择模型”才调用 `AgentService.providerModels`。选择目录项写回同一字段，保存仍使用既有 `AISettings.saveProvider`，不会在保存时查询模型目录。

Swift 通过本地认证的 `POST /agent/providers/models` 发送当前提供方类型，以及对应的目录查询参数。Codex 使用已有 ChatGPT OAuth；兼容提供方使用当前草稿中的地址和 API Key。目录请求不保存草稿，20 秒超时，不跟随重定向，分页游标重复时退出。没有内置目录回退。

目录查询失败只更新提示，不修改模型 ID 或连接状态，不禁用保存按钮。查询期间编辑连接参数后，旧响应不会打开模型选择器。选择器不再按图片输入能力过滤图片生成模型，也不显示未经提供方确认的图片生成能力标记。

Codex Agent 按用户输入的模型 ID 构造传输配置；图片入口保留非空与认证检查，并把用户输入交给后端。两处都不再通过 SDK 内置目录接纳或拒绝模型。传输所需的通用参数不构成模型目录或账号能力承诺。

## 实际检查

- `npm --prefix MCPHelper run build`：通过。
- 最终 macOS Debug 构建：`BUILD SUCCEEDED`，见 [build-macos-final.log](build-macos-final.log)。
- 使用 Seahorse 已有的 Codex 登录信息调用当前实现：上游返回 13 项，包括 `gpt-6.3-astra`、`gpt-6.2-sol` 和 `gpt-6.1-sol`。见 [live-codex-catalog.json](live-codex-catalog.json)。没有记录凭据或账号 ID。
- 实际 Helper HTTP 路由配合本地兼容 API 诊断服务：OpenAI 自定义地址和 Bearer 认证、Anthropic 两页和 API Key 认证均返回期望目录；上游 404 返回查询错误；缺少本地认证返回 401。见 [route-smoke.json](route-smoke.json)。
- 直接构造使用 `gpt-6.3-astra` 的 Codex Agent 成功，未执行推理。
- 新目录测试文件及更新的 Helper、图片测试文件仅执行 TypeScript 类型检查，通过；没有运行测试。
- 额外将历史 Agent runtime 测试纳入类型检查时，发现 9 个 `streamFn` 返回联合类型错误。撤回本任务对该测试的模型名称修改后仍出现相同 9 项错误，见 [existing-runtime-test-types.json](existing-runtime-test-types.json)。本任务没有修正这些既有测试类型问题，也没有将该检查记为通过。
- 新增四个文案键包含英文、简体中文、繁体中文、日文、韩文；JSON 解析通过。
- `git diff --check` 通过。

## 限制

没有执行单元测试或测试套件；没有运行完整设置窗口交互，也没有对返回的每个模型发送推理或图片生成请求。兼容提供方的 HTTP 行为由本地诊断服务验证，没有使用真实兼容提供方账号。构建范围包括工作区已有的无关修改，未提交或发布。

跨 Swift、Helper、OAuth 目录请求和运行时模型接纳的变化按 R2 处理。当前会话没有可启动的独立只读 Reviewer 工具，独立复核尚未完成，任务不能标记完成。
