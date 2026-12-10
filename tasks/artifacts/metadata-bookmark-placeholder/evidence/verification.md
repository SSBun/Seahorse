# 书签品牌占位封面验证

## 实现与范围

主窗口 `ContentView` 使用 `ItemCollectionView.standardGridView`，书签卡片进入 `StandardCardView.previewArea`。原有 `metadata.imageURL` 非空时优先进入远程或本地 Kingfisher 分支；原抓取解析在 `WebMetadataParser` 中将 `og:image` 或 `twitter:image` 放入这个字段。此次保留图片来源、缓存、下载、取消、成功回调和滚动加载条件，仅替换缺图及加载中的占位视图，空白图片路径直接回退。Kingfisher 8.17.1 的 `KFImageRenderer` 在图片未可显示且未配置专属失败视图时继续显示 placeholder，所以失败时同样保留品牌占位。

新增 `BookmarkPosterPlaceholder` 使用原生线性与径向渐变、海马模板标记及书签标题、站点名称、域名；没有联网、生成图片、持久化或数据迁移。新增／编辑窗口的 `posterPreview` 共用此组件，原有远程及本地图片叠加逻辑保留。原生预览对 200 × 96pt 小尺寸省略站点行并限制标题两行，防止标题与底部域名重叠。已有项目的其他未提交修改未回退。

## 标记素材

原图：`docs/design/originals/seahorse-mark-original.png`，1254 × 1254，SHA-256 为 `a497ca1de9ac3eb215234b60f6d25eb01306fd76dbc65ce4fe3e86c9eddcd5c7`，未修改。

复用 `tasks/artifacts/reprocess-app-and-status-icons/evidence/generated/status-master.png` 的已清理透明轮廓。该任务的 `source-identities.json` 记录同一原图 SHA-256；其脚本从源 alpha 清理边缘和眼睛负空间，导出 1024px 母版。本次仅用 ImageMagick Lanczos 从母版缩为 768px，保留 RGBA，独立存为 `BookmarkPlaceholderMark.imageset`，不更改菜单栏图标。

`compiled-assets.json` 来自最终 Debug `.app` 的 Assets.car：模板标记为 768 × 768、非不透明，Template Mode 为 template，编译存储 15368 字节。检查应用目录没有 `seahorse-mark-original.png`；Xcode 仅同步 Seahorse 和 SeahorseTests 目录，设计源目录不属于构建资源。

## 已执行检查

- 最终 `xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO build` 成功，详见 `build-final.log`。
- 对新增视图及两个消费视图运行 `swiftc -parse`。
- `render-placeholder.swift` 为独立原生渲染工具，编译实际新增组件并在临时渲染 bundle 加载构建产物中的 Assets.car。检查 `placeholder-dark.png`、`placeholder-light.png`、`placeholder-compact.png`、`placeholder-sparse.png`、`placeholder-empty.png`，确认原生文字、渐变及海马标记显示；这不是运行主应用后的 GUI 截图。
- 对照任务开始前的 `StandardCardView.before.swift` 和 `AddBookmarkView.before.swift` 检查变化，图片类型、文本类型、保存和抓取逻辑未修改；变更仅在书签缺图展示与加载 placeholder。
- 原图摘要保持不变；资源 JSON、编译资源、差异空白检查通过。

## 限制

未运行单元测试或项目测试套件。未启动完整应用操作真实资料库，也未发送真实图片网络请求；已有图片优先级和失败占位由源码及 Kingfisher 8.17.1 的实际消费者确认，未声称完成端到端网络实测。此次不修改 Raycast 扩展、iOS 或书签列表布局。
