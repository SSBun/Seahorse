# 五语翻译复核与修正验证

## 检查对象

用户要求修复提供截图中的所有翻译问题，并重新检查全部多语言翻译；用户确认英语、简体中文、繁体中文、日语、韩语五种界面语言，保留收藏内容、行为和数据兼容性，不运行测试套件，不提交、推送或发布。

已逐项阅读原799键的四份目标语言译文，复核英文源键及主要动态文案入口。最终资源823键；相对任务开始Git基线，202个键涉及554个语言值的新增或修正。此数量包括新增资源和重试按钮的正确插值键，不代表554处独立缺陷。主要修正：信息补全、密钥、模型、复制检测、剪切、笔记、分类、回收站等误译和术语；清除Gone、Kind、Newest First、No Notes的无关游戏广告内容。日语全角英数字仅规范字母和数字，不强制替换日语标点。

## 根因与实际路径

截图的信息补全列表由AutoParsingService接收错误，原实现把localizedDescription字符串落到Bookmark.enrichmentError；EnrichmentIssuesView把整段动态字符串作为Localizable键查找。AIManager还拼接英文网络和HTTP原因，无法通过已有静态模板翻译。现在新失败保存可识别的英文原因，显示时ErrorLocalization恢复已知模板、HTTP状态与旧Foundation错误，按当前locale解析。旧字段继续为可读字符串，未改Bookmark编码结构；未知第三方原文保持原样。

同一显示解析接入卡片悬停提示、解析进度、图片生成失败、LocalizedMessage及错误Toast。诊断行原有状态字符串和详细解释也在显示时翻译，诊断分类和重试／删除动作没有修改。Provider新增按钮去掉未本地化的用途插值，类型辅助说明在插值前查找当前语言。修正重试按钮把recoverableIDs.count直接写成字面量的问题。

## 资源与构建

- `catalog-audit.json`：823键、五语齐全；缺失、空值、格式参数位置或类型错误、已知广告污染和隐藏控制字符均为零。当前macOS编译器提取418个键，无遗漏。
- `translation-changes.json`：当前资源对Git基线的逐项语言差异，含原值和新值。
- `build-macos-final-05.log`：当前源码macOS Debug完整构建成功，仍有工程原有的非本轮警告。命令为`xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination platform=macOS -derivedDataPath /tmp/seahorse-translation-build CODE_SIGNING_ALLOWED=NO build`。
- `git diff --check -- Seahorse`通过。

## 隔离验证方式与产物身份

`build-preview.py`编译`TranslationPreview.swift`，以`@testable import Seahorse`链接上述产物的实际Seahorse.debug.dylib，复制其五语lproj资源。预览为独立Bundle ID的AppKit .app，通过LaunchServices启动；DataStorage显式使用MockDatabase，StoragePathManager指向独立临时目录，不访问真实资料库，不发起在线AI请求。

预览额外的语言、页面、Diagnostics按钮是验证控制栏，不属于应用产品界面。最初嵌入SettingsView时英文原生工具栏折叠到溢出菜单，后改为验证五个实际设置叶子视图，不将预览的导航、窗口尺寸或其英文控制栏当作产品行为证据。最终预览链接本次真实模块，没有替换错误处理、模型、列表行或设置叶子实现。

- `error-language-matrix.json`：五语恢复截图中的TLS、403、429及中英文Foundation -1011错误，另覆盖本次新产生AIError的403／429 canonical往返与LocalizedMessage直接显示；覆盖当前错误包装、常见诊断原因与未知第三方字符串保持原文。
- `queue-error-matrix.json`：实际AutoParsingService入口对超时、TLS、无效响应、无网络四种URLError及AIError HTTP 403／429，注入metadataLoader失败。六项均进入failed，原始标题及URL保留；Bookmark JSON编码／解码往返保留错误，新服务从解码结果恢复后可按五语显示。403／429保存内容仍含原始HTTP detail，恢复结果与旧HTTP输入的正确翻译逐项相同。这里只验证内存资料库与编码往返，不等同于真实磁盘重启。
- `gui-language-matrix.json`及`issues-*.json`：实际EnrichmentIssuesView从五条旧记录及两条新canonical HTTP记录恢复，在同一窗口连续切换五语，七条原始英文标题不变、403／429保留、固定界面与已知错误随语言更新。`issues-zh-Hans.png`、`issues-ja.png`、`issues-ko.png`已目视检查，目标错误可读、日语／韩语长行能换行。
- `settings-language-matrix.json`及`settings-<语言>-<页面>.json`：五个实际设置叶子视图，共25组合，读取真实正文，检查五语资源被消费。日语、韩语基础页截图已目视检查。未执行真实分类、标签、服务商增删，未改变系统权限。AI页记录中的临时MCP令牌在归档时已移除。
- `diagnostics-language-matrix.json`及`diagnostics-*.json`：实际DiagnosticResultRow对401、403、404、410、429、503、999和TLS原因进行同窗五语切换，已知英文原因不再残留。中文截图已目视检查；长预览的最下方TLS行仅AX完整可见，截图未完整容纳，不以截图证明其完整视觉布局。

## 独立审查TR-1修正

首轮独立审查指出canonical(AIError)错误调用面向显示的message(en)，提前把HTTP detail格式化成完整英文。`before-tr1-queue-error-matrix.json`用真实旧模块复现403保存为`Failed to fetch web content: Access was denied (HTTP 403).`，恢复中文后仍含英文；429同样复现。现canonical只取英文稳定外层模板并保留原始detail，显示时再解析内部原因，未增加数据字段。

修正后final-05完整构建通过，真实模块新增两条canonical HTTP记录的实际列表五语切换、六种队列错误的编码恢复和LocalizedMessage直接显示均复跑；`verify-evidence.py`逐项比较原始HTTP输入、canonical往返、直接消息、队列恢复与实际行文案，`verification-summary.json`记录五语、六种错误场景均通过。设置25组合和诊断五语也在新模块上复跑；资源审计仍为823键、错误为零。最新截图为七记录列表的可见部分，新HTTP第六／七行的完整语言结果以原始AX行快照及矩阵为据，不以首屏截图证明全部记录视觉布局。

## 验证边界

未运行单元测试或项目测试套件，未进行iOS构建或运行、正式Settings scene导航验证、真实资料库修改、应用整体端到端重启、在线AI请求、全部系统对话框和所有错误的实际触发。本轮主要窗口以实际视图的隔离预览验证；菜单、详情等其余入口按静态资源和调用链复核，没有逐个重新操作。未知服务端消息、用户标题和正文保持原文；这类原文不作为漏译。已有旧错误若不匹配已知完整模板或原因，也保留原文，以免猜测错误含义。没有专业母语审校，不作全部语言绝无措辞问题的保证。

## 当前结论

截图中不自然标题及已知英文错误已经在实际对应视图的五语切换中得到修正；全资源复核、格式审计、当前macOS构建、实际队列与编码恢复验证通过。具体覆盖范围以上述材料为限，独立审查及最终快照校验由任务记录追踪。
