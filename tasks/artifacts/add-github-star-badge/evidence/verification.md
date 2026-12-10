# C方案原生分段徽章验证

用户选择HTML中的C方案后，将关于页入口改为紧凑的GitHub／Star单行分段徽章。左侧是本地GitHub模板图形与名称，右侧是次级星标与Star；原生Link、原仓库目标和五语辅助名称保留。没有网络请求或新业务状态。

## 实际检查

- `build-c.log`：当前完整macOS Debug构建成功，SVG已编入资源目录。
- `badge-c-zh-Hans.png`和`badge-c-dark.png`：目视确认两种外观下徽章紧凑、分隔线清楚，GitHub标志随语义前景色变化，没有重复项目名或大灰色按钮底座。
- `badge-verification.json`：五语下原生角色均为AXLink，enabled=true，布局框约144.5×27 pt；辅助名称与当前语言一致。
- 实际按下原生Link后，预览环境的openURL拦截器记录`https://github.com/SSBun/Seahorse`，没有打开外部浏览器或执行GitHub账号操作。
- `verify-source.py`：关于页Link之前的图标、更新菜单、版本和状态声明逐字一致；URL仅有原来的一处。相对本任务修改前基线，文案只新增五语辅助键，删除不再使用的旧链接键，所有其他原有翻译一致。上一版额外的可见CTA键已清理。
- 源码空白检查通过；预览进程已停止。

## 预览方式与边界

预览从当前AboutSettingsView源码编译，只通过类型别名把UpdateManager换为内存夹具，以避免初始化真实更新服务；导入当前Debug模块并复制当前编译资源，Link布局和行为源码未改。窗口宽600 pt，版本号为夹具值；顶部语言／主题按钮不属于产品界面。没有访问用户资料库。

四方案HTML此前已在浏览器检查深浅外观、图标、原仓库href、选择反馈及390px无溢出，保留为设计参考。本次没有再次改动该HTML。

没有运行测试套件、完整VoiceOver或系统键盘审计，也没有端到端重走正式Settings scene、实际更新检查或外部浏览器；主应用未重启。原生Link源码、AX角色和被实际触发的openURL证明入口语义保留，不能据此声称全部系统交互均已操作。未提交、推送或发布。
