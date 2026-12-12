# Agent Markdown 渲染验证

- 使用 SwiftStreamingMarkdown `v0.7.0` 指向的提交 `5f7c04e0558df6146f90d482edb62cb456986bda`。SwiftPM 的稳定版本解析会拒绝该版本清单所用的提交依赖，因此工程直接固定到该提交。`Package.resolved` 记录了新增的完整依赖，原有依赖版本均保持原样。
- 使用 Xcode 26.2 构建 Seahorse Debug。编译及链接产物的目标为 `arm64-apple-macos15.2`，构建返回 `BUILD SUCCEEDED`。工作区源代码基线为 `d94213f4509f`，生成的 Debug 动态库 SHA-256 为 `4eb803ca14c94ce4e59ae4dc667f8ea7e106a74faa6d8024debd1c08ff3e51c0`。
- 本机 Xcode 首次直接构建要求启用 `EquatableMacros`。本次验证使用 `xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' -onlyUsePackageVersionsFromResolvedFile -skipMacroValidation CODE_SIGNING_ALLOWED=NO build`，宏验证选项仅用于这次本地构建。发布工作流在托管 runner 上设置固定的 `EquatableMacros` 指纹。已解析工作流并在临时目录执行该步骤，生成的唯一指纹与锁文件一致。未触发 GitHub Actions。
- macOS 26.5.1 上通过隔离 SwiftUI 宿主打开已编译的 Agent 面板，用本地 HTTP 夹具经正常 `AgentService` 消息路径返回 Markdown。观察到两列、12 行的表格及独立表头，编号列表、Swift 代码块和书签结果卡。HTTP 503 仍显示纯文本错误卡。未点击复制按钮或书签卡。
- `plutil`、Swift 语法解析和 `git diff --check` 均通过。未运行单元测试或项目测试套件。

[标签表格](markdown-table.png) · [列表、代码块与书签结果](markdown-blocks.png)
