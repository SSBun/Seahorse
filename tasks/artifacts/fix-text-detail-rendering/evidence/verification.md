# 文本详情渲染与窗口布局修正验证

## 用户目标与范围

修复截图中的文本详情长行不换行、横向溢出及窗口布局异常；保留文本原文、Markdown源码编辑、自动保存和详情交互。用户已确认目标。不运行单元测试或项目测试套件，不提交、推送或发布。工作区的翻译、Cloudflare和其他任务改动均不归本轮。

## 根因与最终修改

实际链路为`ItemDetailState.showItem → ItemDetailWindow → ItemDetailView → TextDetailContentView → MarkdownTextEditor`。独立编辑器原本就支持宽度跟随和自动换行：基线900／650／1200 pt容器宽度分别534／284／834 pt。因此没有保留修改编辑器换行属性或字体的尝试。

正式开窗基线则膨胀为24439 pt，要求900／650／1200 pt后仍恢复24439 pt，文本容器宽24073 pt；用户进程只读窗口查询也观察到24213 pt宽。`constraints-before-fix.json`显示隐藏的NSTextField占位标题仍有水平750的抗压缩约束、intrinsicWidth20773，并要求标题宽度不超过窗口内容85%；宿主fittingWidth仅700，分栏最小宽度601。仅在隔离进程降低此标题水平抗压缩优先级，窗口立即能按900／650／1200 pt调整，正文恢复换行，见`layout-priority-intervention.json`。

最终生产代码只改`ItemDetailWindow.swift`：

1. 临时标题水平抗压缩改为defaultLow，允许现有尾部截断规则生效，避免标题反向撑开窗口。
2. 原生最小内容宽度从500改为601 pt，匹配左侧内容最小300、分隔线1、固定侧栏300。500 pt基线会裁切右侧；未改变默认尺寸、开窗延迟、双击转发、内容挂载和保存逻辑。

`NSHostingView.sizingOptions`和编辑器`sizeThatFits`尝试未解决问题，均已撤回。`MarkdownTextEditor.swift`及`TextDetailContentView.swift`相对任务开始无变更。

## 构建与实际运行

`build-macos-04.log`为最终源码的macOS Debug完整构建成功日志。命令为：

```sh
xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' -derivedDataPath /tmp/seahorse-translation-build CODE_SIGNING_ALLOWED=NO build
```

`ActualDetailProbe.swift`以独立Bundle ID的AppKit .app启动，`@testable import Seahorse`链接本次完整构建的实际Seahorse.debug.dylib及资源。它直接调用实际`ItemDetailState.showItem`，没有替换窗口类、编辑器、详情根视图、保存服务或存储实现。最终存储为真实JSONStorage，但路径在本次创建的临时目录；`storage-isolation.json`在DataStorage初始化前核对预期与实际根目录的文件系统身份，未通过就停止。

`layout-actual.json`记录最终真实窗口：

| 内容宽度 | 正文文本容器宽度 | 文本布局行数 | 原文一致 | 正文与侧栏留在窗口内 |
| --- | --- | --- | --- | --- |
| 601 | 235 | 165 | 是 | 是 |
| 650 | 284 | 134 | 是 | 是 |
| 900 | 534 | 70 | 是 | 是 |
| 1200 | 834 | 46 | 是 | 是 |

素材含长英文段落、中英混排、Markdown标题、围栏代码和超长连续URL。宽度变化只产生视觉换行，没有向原文插入换行。用AX要求500 pt时，工具因读回不等于请求值报告unverifiable；独立窗口读回为601 pt，且最小尺寸截图正文与侧栏均可见。这是最小宽度约束生效，不把工具返回文字当作唯一结果。

`interaction-results.json`九项均通过：300 ms防抖编辑保存、切换短文本、超长书签标题、图片切换、切回长文本保留编辑、浅色与深色切换保留原文、关闭时刷新未到防抖期限的编辑、重开后保留内容。书签URL为本地about:blank片段，图片为本地2×2 PNG；没有发起在线AI或真实网页抓取。`storage-verification.json`确认关闭前编辑已经实际写入隔离的items.json。

`detail-dark-900.png`、`detail-light-900.png`和`detail-minimum.png`已目视检查：正文按可见宽度换行，独立滚动，右侧Details栏完整可见，Markdown源码高亮仍在。首屏截图不能证明文档底部的全部视觉细节；全段文本宽度与原文一致性另由布局和模型测量支持。

## 验证隔离失误与撤回

早期探针误以为设置`StoragePathManager.customPath`即可隔离实际存储；实际JSONStorage使用StorageManager自行解析目录，因此早期运行向本机旧默认资料目录写入了7条本次生成的长文本素材。发现后停止继续运行并向用户说明。

已按明确记录的7个UUID核对测试内容签名，只从`items.json`及`last-good.json`移除这些条目。清理前先在仓库外创建权限0700的恢复备份，并在写入前检查文件未发生并发变化；回读确认清理前30条、移除7条、剩余23条，剩余条目及恢复快照的其他字段在清理前后语义一致。见`probe-fixture-cleanup.json`。未将这些23条原始资料复制到仓库或提供给Reviewer。没有验证开始前的旧目录完整快照，因此不宣称早期整个读写过程与初始文件逐字节相同。

随后修正探针，在DataStorage初始化前用独立Bundle ID的安全作用域书签明确选择临时目录，并核验文件系统目录身份。`/tmp`与`/private/tmp`指向同一目录，最终用设备号及inode比对，避免URL路径别名误判。最终所有写入、保存与关闭验证均在临时目录内；`legacy-directory-after-cleanup-hashes.json`与`storage-verification.json`确认最终隔离运行后旧目录两文件SHA-256未变化。早期探针的图片目录不存在异常和目录别名检查失败属于验证工具问题，最终探针已经完整跑完九项交互。

## 覆盖限制

未重启用户正在运行的主应用实例，验证使用实际新构建模块的独立原生应用；主实例仍需要加载新构建才会使用修正。未运行测试套件、iOS、在线网页或AI、全部多显示器／缩放组合、真实鼠标双击时序或完整输入法组字测试。详情开窗和编辑器源代码中的这些动作未改，但不把未实测场景记为通过。具体结果和材料身份由任务记录与最终快照绑定。
