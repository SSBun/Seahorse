# 提供方编辑窗口验证

## 实现与调用链

`AgentProviderEditorView` 的模型行采用 `LabeledContent` 和同一 `HStack`，输入框右侧是 **Model List**。目录查询保持原路径。底部操作区固定 Test Provider 在左侧，Cancel 和 Save 在右侧，保留 Escape 和默认确认快捷键。

Test Provider 使用当前草稿的类型、地址、Key、模型和用途调用 `AgentService.testProvider`，通过认证的 `POST /agent/providers/test` 进入 Helper。该路径不读取全局已选提供方，也不调用保存回调。修改草稿或连接状态会取消当前 UI 请求并清除结果；请求 ID 防止旧结果覆盖新配置，关闭窗口由 SwiftUI 任务生命周期取消请求。

Helper 创建独立无工具、无持久会话的最小文本请求。兼容文本提供方限制 16 个输出 token；Codex 使用 SSE，避免一次性诊断保留 WebSocket 会话。Helper 30 秒超时，Swift 请求 40 秒超时，客户端断开会中止 Agent。

图片配置不触发图片生成：OpenAI Compatible 查询所填图片模型的访问权限，Codex 验证所填路由模型的文本请求。界面分别显示检查范围，并明确尚未验证图片生成。

## 观察证据

- `npm --prefix MCPHelper run build` 通过。
- 最终 macOS Debug 构建通过，见 [build-macos-final.log](build-macos-final.log)。
- 实际 Helper 路由诊断见 [provider-test-smoke.json](provider-test-smoke.json)：OpenAI 和 Anthropic 的草稿模型返回 inference 成功；请求使用指定模型，输出上限 16，工具数量为 0；错误 Key 显示上游 401；缺少本地认证返回 401；图片模型访问返回 model-access，没有图片生成调用。
- 使用 Seahorse 已有 Codex 登录信息，对 `gpt-6.2-sol` 发送固定最小文本请求，实际返回 HTTP 200 / inference。
- 初次真实诊断得到成功结果后，进程因 SDK 缓存 WebSocket 未退出。改为 SSE 后复查成功，进程正常退出；这两次调用均已得到明确结果，不属于未知结果重试。
- 通过 cua-driver 启动隔离原生窗口。实际编译生产编辑器和选择器源码，替换认证、网络和保存服务为诊断替身，不操作真实 Seahorse 配置。初始布局见 [editor-initial.png](editor-initial.png)，成功提示见 [editor-success.png](editor-success.png)，失败提示见 [editor-error.png](editor-error.png)。
- AX 实测模型输入框中心 Y 为 696 pt，Model List 中心 Y 为 696 pt，横向间隔 8 pt。Test Provider、Cancel、Save 均位于 Y=939 pt，测试按钮距左侧 16 pt，Save 距右侧 16 pt。
- 原生窗口中观察到测试中 spinner、测试按钮禁用，以及成功和失败后按钮恢复。成功为绿色，失败为红色。一次背景 AX 绑定暂时不可用，重新读取后可用；没有前台输入升级。
- AXSetValue 的文本读回没有证明 SwiftUI 草稿绑定改变，因此没有将那次值写入当作编辑取消的运行证据。编辑取消仅完成源码检查；失败状态通过独立失败初始配置验证。
- 8 个新文案包含英文、简体中文、繁体中文、日文和韩文；JSON 解析通过。`git diff --check` 通过。

## 限制与待办

没有运行单元测试或项目测试套件。兼容提供方由本地 HTTP 诊断服务验证，未使用真实兼容提供方账号。没有实际生成图片，也没有自动化验证真实应用的保存行为、完整取消时序或所有语言布局。原生界面的服务为替身，真实网络链路由独立 Helper 诊断验证。

独立 R2 复核尚未进行：本会话没有独立子 Agent 启动和真实只读工具限制能力。代码、快照和证据均保留，任务不能标记完成。
