# AI Provider 调整验证说明

本轮未执行单元测试、项目测试套件或真实 AI 生成请求。执行了 Debug 构建和隔离应用中的实际 GUI 操作；验证轮次偏多，用户指出后停止重复场景。最后仅对明确发现的选择回退错误做了编译核对，随后只进行静态独立审查。

## 验证环境与版本

使用当前 Seahorse scheme 的 Debug 产物，复制到临时应用，仅修改临时包标识、显示名和签名以隔离偏好设置，并通过 CFFIXED_USER_HOME 隔离资料库。关闭复制监控和自动解析。示例 API key 仅为占位字符串，账号 ID 均由本轮创建。

- [最终构建](build-summary.txt)：包含最后回退修正，构建通过；不是测试命令。
- [GUI 对应构建](gui-build-summary.txt)：下列最后一组截图及 GUI 数据观察对应的构建。此后仅修正移除回退和未配置提示，未改添加/编辑表单的渲染。
- Codex 的真实登录、断开、联网模型目录和生成请求没有完成端到端验证。隔离环境访问现有 Helper 返回 Unauthorized；据此只验证配置入口、取消和失败提示，不声称真实连接通过。
- `codex-panel.*`、`providers-restored.png` 和 `api-panel-validation.json` 是较早阶段的界面证据。Codex 最终失败文案已从默认未连接修正为连接不可用，仅静态核对和编译，不用旧截图证明该文案。

## 已观察的交互

- [最终添加流程](final-add-flow.json)：实际从两个区域的相同菜单添加兼容 API，语义焦点与值写入后保存，显示用途独立的卡片。密钥没有写入 Provider JSON。
- [Agent 新增及模型](added-agent-and-models.json)：保存 Agent 模型和图片模型，图片编辑后 Agent 模型仍保留。
- [图片新增](added-image-provider.json)及[独立选择](independent-selection.json)：图片新增后仅选择图片 Provider，点击原图片卡片不改变 Agent 选择。
- [单用途移除](remove-one-purpose.json)：从 AI 区移除旧格式共享连接，图片用途、选择和示例 Keychain 条目保持。
- [全部移除](remove-all-providers.json)：逐一从实际界面确认移除；最后列表为空，选择为空，示例密钥条目不再存在。
- [重启恢复](empty-after-relaunch.json)：最终界面构建重新启动后仍为空，没有自动插入 Codex。
- [图片菜单](image-provider-menu.json)：只有 Codex 和 OpenAI Compatible，没有不支持图片的 Claude Compatible。
- [示例清理](fixture-cleanup.json)：示例 Keychain 条目逐项查询确认未找到，独立偏好域和临时应用均已清理。未操作真实账号登录或断开。

## 界面

- [深色卡片](providers-dark.png)
- [浅色卡片](providers-light.png)
- [图片 API 配置](image-api-panel.png)
- [空列表重启](empty-after-relaunch.png)

## 最后静态修正

移除卡片原先在连接状态不等于 connected 时调用全局断开回退，可能把查询失败误当成已断开并影响另一用途。现在移除只更新被移除用途的选择，回退仅选择该用途的兼容 API；不会自动选择尚未确认连接的 Codex。只有实际断开结果才使用共享连接的断开回退。此次修正已编译通过，没有重新执行前面整组 GUI。
