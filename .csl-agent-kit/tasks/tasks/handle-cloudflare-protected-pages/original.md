# 改善受Cloudflare验证保护网页的元数据解析

| Field | Value |
| --- | --- |
| Status | Completed (2026-12-08 15:18) |
| Artifacts | [Artifacts](../artifacts/handle-cloudflare-protected-pages/) |
| Kind | Task |
| Artifacts | [Artifacts](../artifacts/handle-cloudflare-protected-pages/) |

## Target
- [x] T1: 对受Cloudflare验证保护而无法直接抓取的网页提供可恢复流程，支持用户正常完成网页验证后提取实际页面元数据；不将验证页当作收藏内容，保留普通网页解析行为，并对仍无法访问的页面给出明确提示

## Scope

覆盖macOS截图中的详情AI解析、新增书签的AI解析与Fetch Info入口；普通抓取入口也应拒绝Cloudflare验证页。用户亲自在应用内完成网站正常验证后，显式选择使用当前页，读取页面可见文本及元数据；不规避验证、不复制外部浏览器凭据、不收集cookie或表单。不改变收藏数据格式或用户已有内容，不运行测试套件，不提交、推送或发布。

## Plan

1. 追踪抓取和WebKit入口，保存含既有翻译改动的实际基线，复现报告站点响应并明确验证页识别条件。
2. 增加共享访问检查与只读页面快照；给会话提供已加载页面输入，避免验证后再次走被拦截的正文／元数据网络请求。
3. 以最小WKWebView桥接创建应用内验证面板，接入详情和新增书签入口，校验URL及异步生命周期并补齐五语文案。
4. 通过确定性诊断、独立Debug构建、受控网页验证场景和普通页面比较完成自检；按实际结果进行R2独立只读审查及最终快照核对。

## Decisions

用户已确认支持应用内正常验证后再解析的完整目标。403本身不等于Cloudflare：仅cf-mitigated=challenge等可靠特征识别为验证页，普通403保持访问受限语义。使用专用验证sheet，避免将现有WKWebView对象扩散到业务模型；复用默认WebKit数据存储，但只把用户显式选择的文本／head元数据快照传给现有解析会话，不转移cookie。SwiftUI缺少直接读取渲染后DOM的能力，因此需要最小NSViewRepresentable桥接。对未完成验证、HTTP错误、页面变化和来源不匹配必须拒绝使用。

## Execution Log

### 001 — 入口、并发及能力核查

实际链路为ItemDetailView／AddBookmarkView → BookmarkParsingSession → AIManager.fetchWebContent；URLSession抓取403即终止，当前会话不能使用WebKit已加载页面。OpenGraphService另行抓取元数据，因此只换正文输入仍会再次受拦截。公开请求https://oceanofpdf.com返回403、server=cloudflare、cf-mitigated=challenge，并含challenge-platform与_cf_chl_opt特征，确认该站点本次确实为Cloudflare challenge，不保存验证token或cookie。

工作区含已完成五语修复任务的未提交更改，已核对该任务Completed（13:43）及相关文件修改时间，并保存六份必要输入的实际基线；不得将其差异归为本任务或覆盖。当前仅本任务写入，无新worktree。独立reviewer载体已检查，工具仅read/grep/find/ls/watchdog_diff/contact_supervisor，acceptanceRole=read-only，支持新上下文且无需worktree；正式派发前另行解析当前模型配置。未运行测试套件。

### 002 — 首版实现与初轮诊断

增加WebPageAccess共享检查及VerifiedWebPage值快照；AIManager／OpenGraph入口识别cf-mitigated和典型验证HTML，普通403使用访问受限语义。BookmarkParsingSession支持已验证快照，使用其正文、元数据和favicon地址，不重走被拦截的三种抓取。详情和新增书签均接入专用验证sheet，显式使用后在sheet关闭时继续原解析／建议流程，新增Fetch Info也可直接使用DOM元数据。页面URL、源URL和导航代次检查防止过期内容应用，允许源导航的同站点正常重定向但拒绝用户跳转的其他文章。

只读DOM提取在WebKit隔离世界执行，限制正文及head长度；只保留title、支持的OG/Twitter/description/icon字段，重建允许属性，排除form、输入框、textarea、contenteditable、隐藏文本和无关meta。新增固定提示已补齐五语。初轮完整Debug和后续增量构建通过；实际Debug模块诊断验证普通抓取、403及200验证页拒绝、普通嵌入widget不误判、已验证会话零重复抓取、错误五语往返及过期输入拒绝。

### 003 — 原生WebKit运行问题及修正

原生诊断发现验证后正文已加载，但responseStatus仍nil导致capturePage被拒绝；进一步responds(to:)确认初版两个回调式策略方法没有注册对应ObjC selector。改用SDK原生async WKNavigationDelegate策略接口后，两个selector均为true，实际HTTP状态从403更新为200；实际controller完成快照读取，重要表单／meta私有字段被排除，取消读取和站内其他文章被拒绝，正常源HTTP重定向被接受。已有before-policy报告及前后状态日志保留。又补充浏览器端cf-mitigated强信号判断，避免200且自定义标题的验证页被读取；其最终构建和复验随后进行。所有验证码操作仅为127.0.0.1自建fixture普通表单，不操作真实Cloudflare验证控件。

### 004 — 最终候选验证与范围隔离

浏览器已补HTTP200 challenge头判断与返回原始网页按钮。详情新增显式“应用网页元数据”，即使AI失败或无修改建议也可独立应用已读取的head信息；仅补空／占位标题及空笔记，保留手写内容及分类标签。15项新增五语文案齐全，保留的817个旧键语义未变；并行批量菜单任务另删除6键、新增2键，不归本任务差异。

build-06最终候选通过，实际Debug模块及原生WebKit诊断全部通过；build-05一度报告并行任务正在修改的ItemDetailWindow类符号缺失，本轮没有修改该文件，build-06前后依赖哈希一致，具体短暂失败原因未确定。原生诊断涵盖403／200验证页、强响应头、完成后DOM读取、表单排除、取消、其他文章拒绝与正常重定向；实际会话验证普通路径、次要metadata失败恢复、快照零重复抓取、取消及五语错误往返。实际AddBookmarkView通过Cua后台AX完成获取信息→验证sheet→使用→标题／简介／预览回填。预览用独立bundle和MockDatabase，未触碰真实收藏；预览和fixture进程已停止。

验证与边界详见[verification.md](../artifacts/handle-cloudflare-protected-pages/verification.md)。真实Cloudflare人工验证、完整应用在线模型调用、详情独立metadata按钮的完整GUI操作及真实库磁盘恢复未覆盖；不把合成验证等同于真实站点已通过。未运行测试套件、提交、推送或发布。

### 005 — 首轮审查TR-1及修正验证

首轮独立只读审查提出TR-1（P1）：300ms延迟保存期间应用网页元数据，旧持久化值可能重新载入并覆盖尚未保存的手写标题／笔记；确认调用链成立，已保存round-01并退回In Progress。修正把当前编辑框标题、笔记、URL合并到更新记录，保存成功后才取消旧延迟任务并重新载入；保存失败保留草稿与原保存任务，源URL保护不变。

build-07通过。直接抽取生产方法并使用实际DataStorage／MockDatabase的受控时序诊断，修正前0.164ms应用后丢失输入、450ms后仍错误；修正后0.668ms应用及450ms后界面状态和存储均保持新标题／笔记，metadata正常更新。didSet模拟SwiftUI onChange和300ms延迟，不把它记为完整GUI操作。TR-1待新鲜独立复审确认；未运行测试套件或Git提交／推送。证据见verification.md新增TR-1章节。

## Task Summary

**抓取与解析服务**：[Services](../../Seahorse/Services/)新增共享访问识别及值快照校验，会话支持渲染后内容并避免重复正文、元数据及favicon抓取。

**网页访问与收藏界面**：[Views](../../Seahorse/Views/)增加最小原生WebKit验证桥接、显式读取和导航来源保护，接入详情、新增AI及获取信息，并提供详情单独应用网页元数据的动作。

**本地化资源**：[Localizable.xcstrings](../../Seahorse/Localizable.xcstrings)新增15项五语访问提示和操作文案，保留并行任务资源维护结果。

**验证材料**：[Artifacts](../artifacts/handle-cloudflare-protected-pages/)保存实际基线、任务差异、独立构建记录、实际模块／原生浏览器诊断、隔离界面截图与限制说明。

## Self Assessment

| 维度 | 等级 | 依据与证据 | 限制 |
| --- | --- | --- | --- |
| Simplicity | A | 复用现有会话、WebMetadataParser、建议应用和存储接口；新增值类型及唯一必要WK桥接，无新依赖或数据迁移。见任务源码差异。 | 两个现有视图各有sheet交接和源URL检查；保留局部实现避免本轮重构既有业务接口。 |
| Stability | A | build-07成功；实际Debug服务及会话、原生WebKit和新增界面验证了普通路径、挑战拒绝、取消、源变化、重定向与回填；抽取生产方法的真实存储时序诊断证明TR-1修正。见verification.md。 | 真实站点人工验证、在线模型、详情新增按钮完整GUI和真实库磁盘恢复未实测，网站策略仍可能拒绝WebKit；没有扩大成功保证。 |
| Completeness | A | 三个约定入口、验证页防护、失败提示、快照恢复及五语均已接入；受控实际界面和模块证明核心流。 | 未覆盖所有网站／显示器／五语布局；这些超出本轮有限验证，不保证任意保护站点均可通过验证。 |

## Result

- T1: verification.md：build-07通过；实际Debug服务／会话、原生WebKit、实际新增获取信息界面验证挑战拒绝、恢复、取消及源保护，快照零重复抓取，15项五语齐全。TR-1生产保存方法时序诊断修正前丢失草稿，修正后立即及450ms后保留标题／笔记并更新metadata。真实第三方人工验证、在线模型及完整详情GUI未实测，不保证任意站点接受WebKit。
- Review gate: Passed — round-02独立复审Findings none，TR-1 resolved；主会话确认草稿合并及成功保存后取消旧任务，时序诊断符合，最终快照及当前产物SHA-256已核对。
## Review Assessment

- Schema: task-review-assessment/v1
- Level: R2
- State: Current
- Reason: 原R2跨服务、原生DOM与异步存储边界仍需独立复审；TR-1已修正并补前后时序诊断，保持既有审查义务。
- Snapshot: snapshot:tasks/artifacts/handle-cloudflare-protected-pages/evidence/b91bade49355803a7536c5c5fb13c93db0583a23da3d760470084b7c7823e216.json#b91bade49355803a7536c5c5fb13c93db0583a23da3d760470084b7c7823e216
- Evidence: verification.md与metadata-apply-before／after.json；其余按源码未变保持有效
- Task fingerprint: f60312fe20667bbe5bfa218051c1d93ab3a69e9606640efe79c369bf002b152e
## Review Reports

- Schema: task-review-reports/v1

| Round | Report | Snapshot | Outcome | SHA256 |
| --- | --- | --- | --- | --- |
| 01 | [Round 01](../artifacts/handle-cloudflare-protected-pages/reviews/round-01.md) | snapshot:tasks/artifacts/handle-cloudflare-protected-pages/evidence/e3dd2d76be9aa8426bad1212090d5807b416b8645a4c2b9d2509e4263b985f3b.json#e3dd2d76be9aa8426bad1212090d5807b416b8645a4c2b9d2509e4263b985f3b | findings | 7f749fc6bacf3288770e2d2f5961d2c46d488c1c5a38c3aa5087addcaac5dde8 |
| 02 | [Round 02](../artifacts/handle-cloudflare-protected-pages/reviews/round-02.md) | snapshot:tasks/artifacts/handle-cloudflare-protected-pages/evidence/b91bade49355803a7536c5c5fb13c93db0583a23da3d760470084b7c7823e216.json#b91bade49355803a7536c5c5fb13c93db0583a23da3d760470084b7c7823e216 | no blocking findings | 6dd5c517224000d0bd9078422bb43ea005cf139f66f0c1202a3f8fb764325a12 |

## Verification

- Passed: 最终72文件快照机械校验通过，build-07产物SHA-256一致；Debug构建成功，浏览器／实际模块／新增界面证据有效，TR-1时序修复及round-02无新问题，自评与限制适用。真实第三方人工验证、在线模型、完整详情GUI和磁盘恢复未测；未运行测试套件、提交推送发布。终验CLI超时留下的写锁已确认拥有进程退出并备份清除，终态操作随后正常继续。
