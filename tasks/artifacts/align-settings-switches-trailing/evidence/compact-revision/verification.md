# 标签对齐与原生小号开关修正

用户确认去掉AI子选项缩进，并使用系统small尺寸。生产修改限于8个已有视图：为13个原生switch分别添加`.controlSize(.small)`，删除AI创建标签行的12 pt左边距。没有对整页设置controlSize，没有缩放、自绘、修改绑定或回调。

## 当前证据

- `build-macos-small.log`：macOS Debug完整构建成功，未运行测试套件。
- `compact-only.diff`：对照本次修正前保存的8文件，逐字检查确认差异只有13处small修饰及一处缩进删除；其他已有修改保留。
- `compact-layout-summary.json`：五语×基础／AI／高级15组合的45次开关观察，加上新增书签／图片／文本和详情的4次观察，共49次均为AXSwitch，布局框统一44×20 pt，原版本为54×24 pt。13个开关在各自面板内容右缘对齐。
- `ai-small-aligned.png`：目视确认自动AI解析和创建新标签的标题／说明左边线一致，开关明显紧凑，仍由系统绘制。预览窗口未激活，所以开关显示系统灰色；AX值仍为1。
- `interaction-results.json`：复制依赖、权限不足保留开启值、AI依赖、自动列数及MCP重启中禁用检查通过。`mcp-state.json`记录Restarting，`mcp-restarting.json`记录同一分支的enabled=false。
- `verification-summary.json`：对照整个任务最初基线，13个绑定、状态声明、权限条件、通知授权与MCP回调检查通过，旧自定义样式无产品引用。源码空白检查通过。

## 夹具复核

最初的MCP检查未通过，采样时模型为Stopped；保留`initial-*`文件，不将其当作通过证据。原验证控制栏采用状态切换，现改为确定性赋值Restarting，并在读取模型和新的AX快照后交叉验收；切回高级页时确定性恢复Stopped。这些修改只在隔离预览夹具中，生产disabled条件和服务代码未改。最终15组合及交互已在该夹具上复跑通过。

## 隔离与限制

沿用独立Bundle ID、独立偏好域，在DataStorage初始化前按设备号和inode核验实际StorageManager临时根目录；视图环境注入MockDatabase。高级页复制监听服务是纯内存替身，其余基础／AI／新增／详情视图来自当前完整构建模块。没有请求真实权限、注册登录启动、点击新增提交或启停MCP服务。设置夹具状态已恢复，两个预览实例已停止。

没有完整操作VoiceOver、系统键盘、真实外部服务或正式Settings scene；未重启用户主应用。原R2独立审查义务仍保留，当前宿主缺少子代理工具，不能将本轮自检记作独立审查通过。旧目录中的54×24证据为上一版历史记录，本轮以compact-revision为准。
