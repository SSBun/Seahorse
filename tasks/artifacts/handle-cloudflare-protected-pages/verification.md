# 受限网页恢复流程验证

## 范围与版本

本次用户确认的目标是：在macOS详情AI解析及新增书签AI／获取信息入口中，对Cloudflare或普通403提供应用内人工验证后的恢复路径，排除验证页元数据，保留普通抓取与已有收藏格式。未运行测试套件、提交、推送或发布。

本任务修改8个源文件／资源：AIManager、OpenGraphService、BookmarkParsingSession、WebPageAccess、ItemDetailView、AddBookmarkView、WebPageVerificationView及Localizable.xcstrings的15项新增文案。实际基线为[baseline.json](evidence/baseline.json)，不直接用Git HEAD归属整个差异；其已包含此前未提交的翻译修复。

[任务源码差异](evidence/task-owned.diff)包含7个Swift文件的任务差异；资源新增的完整五语数据单列于[catalog-task-owned.json](evidence/catalog-task-owned.json)。并行批量菜单任务删除6个旧键、新增2个Batch Parsing键，详见[catalog-audit.json](evidence/catalog-audit.json)，不归本任务。其余817个保留的旧键语义未变。本任务未修改并行任务的ItemDetailWindow、ContentView等文件。

## T1：入口与结果消费

- 详情：ItemDetailView.startAIParsing → BookmarkParsingSession → AIManager.fetchWebContent／OpenGraphService.fetchMetadata。访问失败暴露验证入口，sheet显式读取并关闭后校验源URL，重新向会话传入VerifiedWebPage。现有建议仍通过原diff选择应用。另提供“应用网页元数据”，供AI失败或没有建议时独立应用已经读取的head信息；保存前重查编辑URL与持久化URL，保留手写标题、笔记、分类及标签，仅补空／占位标题及空笔记。
- 新增AI：同一会话／sheet快照路径，保留原建议选择与保存。
- 新增获取信息：OpenGraphService访问失败 → purpose=metadata验证sheet → 从已验证DOM解析WebMetadata → 更新标题、简介、图片预览及favicon。此路径不需要模型请求。
- 共享HTTP检查在状态码处理及HTML元数据扫描之前执行。cf-mitigated=challenge是强信号；无该头的典型验证标题需要同时有Cloudflare特征。普通403标为访问受限，不将其全部称为Cloudflare。浏览器还直接检查HTTP响应头，因此200且自定义标题的challenge也会被拒绝。
- 浏览器校验原生HTTP状态、当前URL、导航代次及原生跟踪的源重定向。正常同站点源导航可重定向；用户点开其他文章、源输入改变、读取中导航或取消均不能应用旧结果。页面可返回原始地址；仍拒绝访问时显示固定本地化提示。

## 构建

[构建命令](evidence/build-command.json)使用独立DerivedData、锁定依赖、Debug arm64及CODE_SIGNING_ALLOWED=NO。初轮完整构建通过。最终修正候选[build-07.log](evidence/build-07.log)为BUILD SUCCEEDED；此前build-06完成原生浏览器和实际新增界面验证，TR-1修正只改变详情元数据保存方法。三种初始诊断成功链接实际Debug模块，新时序诊断重新链接build-07模块。[当前运行产物哈希](evidence/runtime-identity.json)记录最新dylib及主二进制，build-06身份保留于runtime-identity-before-review.json。

build-05曾短暂报告ItemDetailWindow符号缺失；同一工作区的文本布局任务正在修改该文件。本任务未修改它，重跑build-06通过，前后依赖文件哈希见[build-06-dependency.json](evidence/build-06-dependency.json)。未证明短暂失败的具体原因，不将其作为当前构建失败。仍有工程已有警告，不声称零警告。签名关闭不验证签名、公证或发布。

## 实际模块与原生WebKit诊断

[AccessPipelineProbe.swift](evidence/AccessPipelineProbe.swift)通过@testable import调用实际AIManager、OpenGraphService和BookmarkParsingSession。仅模型回复及favicon探测被受控闭包替代，无在线模型调用。[结果](evidence/pipeline-results.json)观察到：

- 普通HTTP标题和OG元数据保持正确；含普通Turnstile widget的正文不误判。
- 两个实际抓取服务都拒绝403 challenge、200典型challenge、200自定义标题且有challenge头，以及普通403；语义区分验证与访问受限。
- 已验证会话正文／元数据／favicon网络抓取各0次，模型闭包1次，输入为快照正文。
- 普通会话调用各原操作1次；仅次要元数据失败时仍暴露验证恢复。快照重试没有增加这三种网络调用，模型闭包继续正常执行。
- 未完成验证、过期源和错误文章被拒绝；取消解析不返回output。
- 固定错误经过真实ErrorLocalization.canonical及显示链路往返，五语均正确。

[BrowserAccessProbe.swift](evidence/BrowserAccessProbe.swift)使用实际WebPageVerificationBrowser和原生WKWebView，仅读取127.0.0.1合成页面，采用非持久化网站数据存储。模型、Cookie值及外部浏览器凭据不被读取。fixture普通按钮仅设置其本机合成访问状态，不是第三方验证码。

[原生结果](evidence/browser-results.json)确认：403时拒绝；合成验证完成后读取到实际文章及OG图片URL；表单、密码、contenteditable、隐藏文本及csrf meta未进入输出；取消读取及站内其他文章被拒绝；正常源HTTP重定向允许；200自定义标题challenge头拒绝。初版策略回调未注册ObjC selector的问题已由此诊断发现并修正为SDK async delegate接口，前后状态见[状态日志](evidence/browser-results.json.states.log)及[修正前结果](evidence/browser-before-policy-fix.json)。

## 实际新增界面

[WebAccessPreview.swift](evidence/WebAccessPreview.swift)挂载实际AddBookmarkView，使用独立bundle及MockDatabase。通过后台AX操作实际控件，未移动用户指针：输入本机保护URL → 获取信息出现中文验证提示 → 关闭提示并打开验证sheet → 合成普通表单完成后点击使用此网页 → sheet关闭，实际标题／简介字段及预览图回填。没有点击保存到真实库，也没有模型调用。

- [验证前](evidence/ui-verification-before.png)、[验证后](evidence/ui-metadata-applied.png)
- [验证前AX](evidence/ui-before.json)、[回填后AX](evidence/ui-after.json)

自己创建的预览及fixture服务已停止，Cua会话已结束。截图只证明隔离实际视图；不能解释为启动了完整正式应用。

## TR-1：延迟编辑保存与应用元数据

独立首轮审查确认300ms延迟保存期间，新动作可能读取旧持久化标题／笔记，loadItemData再触发旧值保存并覆盖输入。修正直接合并当前bookmarkTitle、notes及bookmarkURL到待保存记录；只有updateBookmark成功后才取消旧标题／笔记／URL保存任务并重新载入。失败时保留编辑状态及原延迟任务，URL不匹配仍在合并前拒绝。

[build-metadata-apply-probe.py](evidence/build-metadata-apply-probe.py)直接从当前生产文件抽取applyVerifiedMetadata方法，生成修正前／后两个独立诊断；修正前精确移除本轮六行合并／取消代码。使用真实DataStorage和MockDatabase，didSet模拟原onChange的300ms保存及load后重调度；这不等同完整SwiftUI GUI。

[修正前](evidence/metadata-apply-before.json)在0.164ms内应用，标题被恢复为Existing title、笔记被替换成Website summary，450ms后仍错误，preserved=false。[修正后](evidence/metadata-apply-after.json)在0.668ms内应用，界面状态和存储的Fresh handwritten title／notes立即及450ms后均保持，网页metadata同时更新，preserved=true。源码提取身份见[metadata-apply-source.json](evidence/metadata-apply-source.json)，两程序均编译运行成功，build-07通过。此证据替代先前对该保存方法只有静态检查的覆盖；完整正式GUI仍未实测。

## 限制

未替用户完成真实Cloudflare人工验证；报告站点仅确认了403及challenge响应特征，见[公开响应观察](evidence/reported-site-observation.json)。真实站点是否允许嵌入式WebKit验证仍由网站策略决定，未宣称该站已经成功通过验证。此实现不导入外部浏览器cookie，也不修改指纹或代理。

详情页／新增AI的会话输入、错误、恢复和消费经源码跟踪及实际模块诊断；未对完整正式应用进行在线模型调用，也未完整操作详情页的新元数据应用按钮或真实资料库磁盘恢复。该按钮的源URL和失败路径为静态检查，成功保存与延迟编辑交互另有上述抽取生产方法的实际存储诊断。未验证所有站点、显示器和五语窗口布局；15项新增译文完整性及错误动态五语切换已检查。
