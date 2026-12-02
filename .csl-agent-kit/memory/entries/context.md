---
title: 项目基础信息
summary: Seahorse 的 MIT 授权、Swift 语言模式与 README 徽章、Codex 集成、书签解析与滚动渲染、Provider
  隔离、macOS 设置、本地存储、Raycast 及 Firebase 配置。
---

- [2026-11-10] Seahorse 的 Codex 集成涉及 Agent 调用、授权连接状态及图片模型选择；`MCPHelper/src/helperServer.ts` 提供模型能力信息，`MCPHelper/src/codexAuth.ts` 处理授权状态、登录及断开连接。
- [2026-11-10] 书签 AI 内容解析入口为 `Seahorse/Services/AIManager.swift` 的 `parseBookmarkContent()`；书签 Agent、自动解析与批量解析是核对 Provider 路由时的不同功能入口。
- [2026-11-19] macOS 书签解析经 `AgentService.parseBookmark()` 读取所选 Agent Provider 并调用 MCP Helper：Codex 复用 OAuth，OpenAI Compatible 与 Claude Compatible 使用各自配置。Helper 为每次解析创建独立会话，不携带书签搜索工具，以隔离批量任务上下文。其他平台由 `AIManager` 使用 `AISettings` 的 API Token、Base URL 和模型直接发起 OpenAI 兼容请求。两个分支共用结构化结果的解码和解析策略。
- [2026-11-23] macOS 的存储位置入口在 `Seahorse/Views/Settings/BasicSettingsView.swift`，通过 `StoragePathManager` 修改存储目录；JSON 持久化实现位于 `Seahorse/Database/JSONStorage.swift`。`Seahorse/Storage/StorageManager.swift` 将 JSON 数据目录与本地图片目录分别定位在存储根的 `Data` 和 `Images` 下。`resolveImagePath` 保留 HTTP(S) URL，对本地文件 URL、绝对路径和文件名解析本地文件位置。
- [2026-11-23] Seahorse macOS 书签同步使用的 [Firebase 项目](https://console.firebase.google.com/project/seahorse-289b2/overview) ID 为 `seahorse-289b2`，已注册 Bundle ID `com.csl.cool.Seahorse`。项目创建时采用 Spark 免费方案，关闭 Google Analytics 和 Gemini。客户端使用该项目为此 Bundle ID 生成的 `GoogleService-Info.plist`。
- [2026-11-23] Firebase 项目 `seahorse-289b2` 的[默认 Cloud Firestore 数据库](https://console.cloud.google.com/firestore/databases?project=seahorse-289b2) 位于香港 `asia-east2`，采用标准版和 Firestore 原生模式。用户通常在中国使用 Seahorse，因此为此数据库确认了香港地区。数据库创建后无法原地更改地区。数据库以生产模式创建，初始规则默认拒绝客户端读写。
- [2026-11-23] Seahorse macOS 设置页将相关设置相邻排列。MCP 配置位于「AI」，由 `Seahorse/Views/Settings/AISettingsView.swift` 引入 `MCPSettingsSectionView`，自动解析、解析语言和补充解析指令也在「AI」中连续排列。「基本」将外观与卡片样式相邻排列，并集中放置存储位置、备份及导入导出。「高级」将辅助功能权限说明放在复制检测下方。
- [2026-11-23] `Seahorse.xcodeproj/project.pbxproj` 通过 Swift Package Manager 引入 `firebase-ios-sdk`，其中 `FirebaseAuth` 和 `FirebaseFirestore` 的框架链接限定为 macOS。
- [2026-11-23] macOS「设置 → 基本」的 Firebase 书签同步入口由 `Seahorse/Views/Settings/FirebaseSyncSettingsView.swift` 实现。视图加载时若尚无默认 Firebase App，则从主应用 bundle 读取 `GoogleService-Info.plist`，确认 Project ID 为 `seahorse-289b2` 且配置的 Bundle ID 与运行中的应用一致后初始化默认 App。默认 App 可用时显示邮箱密码登录或当前账号及退出入口。
- [2026-11-28] Seahorse 的 Raycast 扩展位于 `raycast-extension/`，命令为 **Search Bookmarks**，副标题为 **Seahorse**。`src/bookmarks.ts` 只读访问所选资料库下的 `Data/items.json`，默认资料库为 `~/Library/Application Support/Seahorse`，扩展的 **Seahorse Library Folder** 设置指向包含 `Data` 的资料库根目录。加载时筛选 `itemType` 为 `bookmark` 且 `deletedAt` 为空或缺省的书签。搜索按不区分大小写的关键词匹配标题、网址和备注，每个关键词都须匹配。`src/search-bookmarks.tsx` 提供 HTTP(S) 网页打开、复制网址和重新读取资料库的动作。本地安装与配置见 `raycast-extension/README.md`。
- [2026-11-28] Seahorse 的 Raycast 书签搜索结果使用 `Grid.Item` 卡片，将网址作为副标题显示在标题下方。长网址可被界面截断，复制动作使用完整网址。`raycast-extension/src/bookmarks.ts` 优先选用已保存的 HTTP(S) `icon`，其次为 HTTP(S) `metadata.faviconURL`，两者均无可用地址时才从 HTTP(S) 书签网址构造站点根目录的 `/favicon.ico`。`src/search-bookmarks.tsx` 将选中的图片地址传给卡片并配置 `Icon.Bookmark` 作为回退，无图片地址时直接使用该图标。
- [2026-11-30] 用户要求 Seahorse macOS 书签网格 MUST 在滚动过程中渲染图片，MUST NOT 采用等待滚动结束才渲染的逻辑。会话报告已在 `Seahorse/Views/Lists/ItemCollectionView.swift` 取消书签网格等待停滚的加载条件，`Seahorse/Views/Cards/StandardCardView.swift` 对本地与远程海报使用异步磁盘读取和后台解码；卡片进入视野后开始加载，图片就绪后显示。会话实测覆盖主动滚动，惯性阶段仅确认共用代码路径、尚未实测；本批未独立核验源码或运行结果。
- [2026-12-02] Seahorse 根目录 `LICENSE` 采用 MIT，版权声明为 `Copyright (c) 2026 Silas (SSBun)`，根 `package.json` 的 `license` 为 `MIT`。`docs/assets/README.md` 明确项目自有素材适用根 MIT 许可证，第三方素材及截图中的第三方内容保留各自许可证与权利；项目 MIT 授权不替代第三方许可。本批已读取上述许可证、包声明及素材说明。
- [2026-12-02] `Seahorse.xcodeproj/project.pbxproj` 的四处 `SWIFT_VERSION` 均为 `5.0`，表示 Swift 5 语言模式；根 `README.md` 的 Swift 徽章使用静态 `Swift-5` 图片地址，不自动检测编译器版本。该徽章不能证明实际使用 Swift 5 编译器，Swift 6 编译器也可按 Swift 5 语言模式编译。本批已核对上述工程配置及徽章地址，未核验实际构建所用编译器版本。
