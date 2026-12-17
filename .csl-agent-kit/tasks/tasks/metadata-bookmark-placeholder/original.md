# 为缺少图片的书签提供元数据占位封面

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-10 10:42) |
| Artifacts | [Artifacts](../artifacts/metadata-bookmark-placeholder/) |
| Kind | Task |

## Scope

macOS 书签网格以及新增／编辑书签预览的缺图展示。保留现有图片优先级、抓取、缓存、保存和滚动加载机制。设计原图只保存在设计目录，不打包进应用；应用使用独立衍生标记。不修改 Raycast、iOS、列表或其他类型卡片。

## Target
- [x] T1: 书签缺少海报和分享媒体图片时，展示基于其元数据设计的美观占位封面，已有图片的书签保持正常展示。

## Plan

1. 四种样式的单页可交互预览已交付，用户已选择第一种品牌渐变。
2. 原生占位组件已接入书签网格和新增／编辑预览。
3. 构建、原生组件渲染、图片分支对照、素材原图和打包边界检查已完成，执行最终验收。

## Decisions

用户接受初始目标，随后要求四种网页样式和深色模式。用户纠正过度几何设计后选择第一种渐变，并指定使用 Seahorse 标志轮廓加强品牌辨识。用户提供 1254px 原图，明确保存为项目源素材且不打包；原图已原样保留。最新请求明确将第一种设为默认海报占位。默认样式保留渐变、站点、标题、域名及低对比海马水印。

## Execution Log

### 001 — 四种样式预览

新增 docs/design/bookmark-placeholders.html，提供流光渐变、编辑刊物、几何构成、静谧站点四种封面，支持编辑标题和域名及三个示例。使用本地 CSS 绘制，不调用图片服务或外部字体。浏览器实拍检查桌面四卡片；空标题 read.cv 四种封面均回退为 Read；390px 窄屏为单列，修正网格最小宽度后无横向溢出。未运行单元测试。应用实现尚未开始，当前工作区其他已有改动未处理。

### 002 — 样式迭代和原图保留

按用户反馈增加深浅切换，收敛第三种为自然站点占位，第一种加入海马水印。早期 54px 菜单栏素材放大模糊，用户提供原图后将原始字节保存到 docs/design/originals，并更新网页引用。源图 SHA-256 与下载文件一致，不加入 Xcode 资源。

### 003 — 默认占位接入及验证

追踪主窗口网格与新增／编辑预览；共享 BookmarkPosterPlaceholder 接入缺图与图片加载 placeholder，保留原图来源和成功、失败、缓存回调。复用同源高分辨率已清理轮廓导出 768px 独立模板素材，原图摘要不变。最终 Debug 构建通过；独立原生渲染组件加载编译资源后检查深浅、200pt 紧凑卡片、空标题和空元数据，修正紧凑标题与底部域名重叠。编译资源确认 768px 标记、15368 字节存储，原图未进入应用包。详情见 verification.md。未执行测试套件或操作真实资料库。

## Task Summary

**书签卡片**：[卡片目录](../../Seahorse/Views/Cards/) 新增共享品牌渐变占位组件，并替换网格书签缺图及加载占位；标题、站点和域名直接使用现有元数据。

**书签编辑预览**：[新增条目目录](../../Seahorse/Views/AddItems/) 使用相同占位组件，保留已有图片覆盖显示。

**衍生标记**：[资源目录](../../Seahorse/Assets.xcassets/BookmarkPlaceholderMark.imageset/) 新增 768px 透明模板标记，避免放大小型菜单栏资源，不修改原有图标。

**设计源素材与预览**：[设计目录](../../docs/design/) 保留四样式交互网页、深浅模式及用户提供的原始素材，设计源文件不参与应用资源打包。

## Self Assessment

| Dimension | Grade | Basis and evidence | Limitations |
| --- | --- | --- | --- |
| Simplicity | S | 共享一个原生展示组件，两个直接消费入口复用；不增加服务、状态、网络、依赖或持久化。详见 verification.md。 | 为保证水印清晰增加一个必要的独立衍生资源；无已知多余架构。 |
| Stability | A | 最终 Debug 构建、语法、原生渲染和现有图片分支对照通过；原图及打包边界已核对。 | 未运行测试套件或端到端网络请求；现有图片和失败回退依据当前源码链路，不能替代所有运行时观察。 |
| Completeness | A | 选定的第一种品牌渐变已成为网格及编辑预览默认占位；深浅、小尺寸和空元数据原生渲染及编译素材已检查。 | 未启动完整应用核对真实资料库和全局主题；组件原生渲染覆盖本次局部展示要求，其他平台不在范围。 |

## Result

- T1: 第一种品牌渐变已接入 macOS 网格和新增／编辑预览；metadata.imageURL 优先分支保持，nil及空白路径和Kingfisher加载占位使用共享原生组件。最终Debug构建、五种原生渲染、编译资源及原图摘要检查通过，详见 evidence/verification.md；未实测完整应用与网络、未运行测试套件。
- Review gate: Skipped — See Review Assessment for the recorded exemption
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R1
- State: Current
- Reason: 局部展示替换和独立模板资源，无业务状态、数据格式或网络路由改变。
- Snapshot: tasks/artifacts/metadata-bookmark-placeholder/evidence/deliverable-identities.json
- Evidence: tasks/artifacts/metadata-bookmark-placeholder/evidence/verification.md；build-final.log；compiled-assets.json；placeholder-dark/light/compact/sparse/empty.png
- Result clarity: 用户明确选择第一种Seahorse品牌渐变并要求默认占位，已有海报保留、设计原图不入包边界清楚。
- Bounded impact: 修改限共享展示组件、网格和编辑预览的缺图入口及独立标记资源；已有图片消费路径、成功失败回调及其他类型分支已与任务开始前文件对照。
- Low risk: 可逆展示变化，无持久化、权限、真实资料库操作或发布；原图SHA256保持且不在应用包中。
- Sufficient verification: 最终Debug构建和Swift语法通过；真实组件在带编译Assets.car的独立渲染bundle完成深浅、紧凑、稀疏和空元数据观察；768px模板资源约15KB；既有图片优先和失败placeholder经当前消费者源码确认，端到端网络与完整GUI未实测。
- Task fingerprint: 2dc61738f7f55959a20b4084a673f7f11bc2266b9412c400b970a609178a9077

## Verification

- Passed: 最终交付8文件SHA256已保存，完成后无相关源码漂移；最终Debug BUILD SUCCEEDED，语法与diff空白检查通过，资源JSON与原图SHA256正确；原生渲染标记清晰且紧凑标题不覆盖域名。未运行测试套件、未启动完整应用。
