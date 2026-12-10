# 原生开关右侧布局验证

## 目标与范围

用户确认开关统一放到所属面板右侧，并要求控件尽可能采用内建原生控件。本轮覆盖macOS设置的9个业务开关，并修正新增／详情面板的4个原生收藏开关；不重构无关页面，不转换既有复选框，不改变绑定、权限、通知授权或服务启停逻辑。

## 实现

生产修改为SettingsView、BasicSettingsView、AdvancedSettingsView、AISettingsView、MCPSettingsSectionView，新增书签／图片／文本和ItemDetailView的收藏标签布局，以及删除LeadingSettingsToggleStyle。其他工作区翻译、Cloudflare、批量工具栏和详情窗口改动不归本轮。

- SettingsView改用内建`.toggleStyle(.switch)`，移除强制靠左的自定义样式实现及引用。
- 基础2项、高级4项、AI2项、MCP1项均使用原生Toggle。标题与说明作为左侧label，右侧保持原生开关，未自绘轨道、滑块或处理点击手势。
- 自动列数仍明确显示“自动”，关闭时手动分段选择另起一行，采用原生Picker并保留可访问标签。
- AI创建标签的文字左侧缩进12 pt，开关仍与父项右缘一致。
- 权限提示与授权按钮保留在复制检测下方；滑杆、时间读数、分段选择、下拉、按钮和文本编辑器继续采用原生控件。
- 原有开关绑定、StateObject／AppStorage声明、权限disabled条件、通知授权与MCP restart回调保持。为合并后的说明补充辅助提示，原生Toggle承担交互和系统键盘语义。

新增书签／图片／文本和详情中的收藏开关已使用原生switch，但实际600／900 pt预览发现其标签按内容收缩，开关右缘分别落在290／825.5 pt而非面板内容右缘676／984 pt。现在只为标签补充可用宽度及明确的辅助功能名称，保留绑定与原生switch。`other-panels-before.json`与`other-panels-results.json`记录四面板前后几何；最终四项右缘准确对齐，AX值切换均通过。新增面板使用内存资料库、空输入，没有点击保存；详情使用本地about:blank书签夹具和内存资料库。

智能收藏的默认Toggle及显式checkbox组件不机械转换，避免改变选择语义。

## 构建与静态对照

`build-macos-03.log`：当前代码macOS Debug完整构建成功，不表示无警告。命令使用项目现有scheme：

```sh
xcodebuild -project Seahorse.xcodeproj -scheme Seahorse -configuration Debug -destination 'platform=macOS' -derivedDataPath /tmp/seahorse-translation-build CODE_SIGNING_ALLOWED=NO build
```

`verify-evidence.py`对照修改前的10文件基线，13个绑定目标顺序一致；StateObject／AppStorage声明未变；权限禁用条件、通知授权和MCP重启调用计数与原始文件一致；旧样式定义和产品引用均已移除。MCP文件本来有两处restart调用（启用变化、重新生成token），没有删除或新增。生产源码空白检查通过。

## 隔离预览方式

`NativeSettingsProbe.swift`创建独立Bundle ID。初始化视图前，先用安全作用域书签选定临时目录，按设备号和inode核对StorageManager实际目录；数据环境使用MockDatabase，偏好使用独立应用域，不接触用户资料库。`probe-isolation.json`记录核验结果。

基础与AI页直接链接本次完整Debug模块中的实际视图；新增及详情面板也直接使用实际模块视图。高级页由当前AdvancedSettingsView源码编译，仅用纯内存ProbeCopyMonitor替换复制监听服务，以安全控制权限和启用分支。生成文件`ProbeAdvancedSettingsView.swift`只增加导入和服务别名，布局、绑定引用与回调源码未改。它能证明对应布局和受控状态的呈现，不能证明真实系统权限授予或真实复制监听启动行为。

MCP仅改变实际MCPSettings.status来检查restarting禁用，不点击启用开关。AI服务商为空，状态刷新入口会在请求前返回；MCP token预置为明确的夹具字符串。启动项、系统通知与真实权限按钮均不点击，不启动helper/server，不请求系统权限。预览顶部的语言、页面、权限、主题及State按钮为验证控制栏，不属于产品界面。

## 观察结果

`layout-language-matrix.json`记录600 pt窗口、五语×三页面共15种组合：基础2、AI3（含MCP）、高级4个开关均存在，均为原生AXCheckBox语义、54×24 pt尺寸；所有开关右边缘落在卡片内容右缘（窗右减46 pt），误差不超过1 pt。受控子项缩进没有移动开关右缘。AX树未截断；部分下方行在首屏之外，其几何证据不等于全部滚动位置均已拍照。

已目视检查中文基础页、中文AI、中文高级深浅外观及日语／韩语高级页截图。可见标题、说明与开关关系正常，长文案在剩余宽度内排版，滑杆和权限状态保留。native开关在非活动窗口中显示系统灰色外观，实际AX值分别记录0／1，不能仅凭颜色判断关闭或禁用。

`interaction-results.json`支持以下有界结果：

- 复制检测纯内存绑定可切换，关闭后依赖的反馈行隐藏，恢复后出现。
- 受控权限不足时复制开关disabled，原来的on值保留。
- 实际MCPSettings处于restarting时开关disabled，未调用restart或启动服务。
- 实际AISettings绑定变化后创建标签行正确隐藏／显示。
- 实际AppearanceManager自动列数绑定变化，手动选项分支更新，完成后恢复初始值。

设置与其他面板结果均已在最终03构建模块上复跑；`task-source.diff`从各文件修改前保存的基线生成，避免混入AddBookmarkView、ItemDetailView原有其他任务改动。

## 覆盖限制

未运行单元测试或项目测试套件，没有实际操作登录启动、系统通知授权、真实复制权限或MCP启停；这些生产路径通过代码绑定／条件／回调对照确认未改，不宣称运行验收过外部系统效果。没有切换系统辅助功能权限、注册登录项、发出在线AI请求或启动MCP服务。未启用VoiceOver或逐一发送系统键盘事件；保留原生控件与辅助标签，并检查其AX角色与名称，不等于完整无障碍审计。新增／详情面板的四个收藏开关已在实际视图中读取几何并切换AX值；没有点击提交、验证全部新增流程或在线书签操作。智能收藏本轮为静态核查。未重启用户主实例；使用本次构建模块的隔离预览验证，正式Settings scene导航和全部窗口组合未重新端到端操作。不提交、推送或发布。
