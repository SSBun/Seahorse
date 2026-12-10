# README 当前事实核对

核对范围是当前工作区源码，不是新发布版本。GitHub公开API的latest返回v1.15.1（2026-11-10发布），原始响应保存于latest-release.json；文档本次核对日期使用本机日期。

| 事实 | 实际入口与消费路径 | 文档边界 |
| --- | --- | --- |
| 当前图标 | AppIcon.appiconset/icon_512x512@2x.png；与docs/assets/logo.png字节不同 | 同步文档logo与封面内嵌图，不改应用或扩展运行资源 |
| 五种UI语言即时切换 | Models/Language.swift的AppLanguage五项 → Services/LanguageManager.swift保存app_language并发布locale → SeahorseApp.swift为主窗/设置/Agent/图像生成场景注入locale | 不将十种README语言写成十种UI语言 |
| 原生界面/关于页 | SettingsView.swift五页；AboutSettingsView.swift的GitHub/Star分段Link | 关于页提供更新检查/更新日志；Advanced只有复制、反馈、重复采集日期、通知 |
| 工具菜单 | ContentView.swift.toolbar中的Tools → showingBatchOperation、showingDiagnosticResults、image-generation窗口 | 不写成仍各自常驻工具栏的按钮 |
| 手动网页验证 | AddBookmarkView/ItemDetailView捕获offersBrowserVerification → WebPageVerificationView → 用户完成验证/登录并点Use this page → VerifiedWebPage.validate → BookmarkParsingSession或元数据消费 | 不声称自动破解或保证通过所有站点；未实际访问受限站点 |
| HTML书签索引 | BasicSettingsView导出 → ExportImportManager.exportData → writeFullExport → writeBookmarkIndexHTML → 内嵌数据、搜索/分类/收藏筛选 | 额外生成index.html，完整恢复仍需要Data/Images；包含网址和备注，favicon函数实际请求Google图标服务；不声称完全离线或无需检查即可分享 |
| Agent与MCP权限区别 | agentRuntime.ts仅构造只读搜索/读取工具；tools.ts注册create/update/delete → Swift MCPBookmarkBridgeService对应处理 | 内置书签Agent只读；外部MCP可写入/删除，不能宣称全部AI接口只读 |
| Markdown文本 | ItemDetailView.text分支 → TextDetailContentView → MarkdownTextEditor(isEditable:true) | 编辑与预览，不写性能保证 |
| Raycast | package.json命令与目录偏好 → readBookmarks读Data/items.json，排除已删除和非书签 → searchBookmarks要求全部词匹配标题/URL/备注 → 只对HTTP(S)提供浏览器动作 | 只读、无MCP/AI依赖；图标回退会访问网络；与DMG分开本地安装 |
| 构建要求 | project.pbxproj macOS15.2/Swift6.0；CI Xcode26.2/Node22.22.2 | 保留现有源构建命令，不运行依赖安装、构建或测试；不新增兼容性声称 |

已目视查看现有主展示图：保留用户指定library.png原始字节与路径，SHA256为5a9fbad4ec83ab60360fbb46c553e40e13fd78af424b360e140e957cad56f5cb。它是较早的界面展示，图注应明确工具栏与当前源码可能不同。不能把关于页的隔离夹具当成主应用产品截图。

GitHub公开og:image仍指向2026-12-02的既有托管URL。本次没有修改远程设置，新封面生成后应明确待重新上传，不能把本地文件更新视为远程配置成功。
