<div align="center">
  <img src="../docs/assets/logo.png" width="80" height="80" alt="Seahorse 当前应用图标">
  <h1>Seahorse 书签搜索</h1>
  <p>在 Raycast 中查找本机 Seahorse 书签。</p>
  <p><a href="../README_ZH.md">应用说明</a> · <a href="../README.md">English</a> · <a href="https://github.com/SSBun/Seahorse/issues">反馈问题</a></p>
</div>

## 当前能力

在 macOS 的 Raycast 中运行 **Search Bookmarks**，按标题、网址和备注搜索书签。搜索不区分大小写；输入多个词时，结果需要同时包含所有词。

- 以卡片显示海报和标题，网址位于标题下方。
- 回车在默认浏览器中打开选中的 HTTP 或 HTTPS 链接；动作菜单提供复制网址和 **Refresh Bookmarks**。
- 只读取书签，排除已删除条目；不搜索图片和文本条目，不修改资料库。
- 直接读取本机 JSON，不依赖 MCP 或 AI 服务。只要资料库已保存到磁盘，搜索不要求 Seahorse 保持运行。

海报使用书签元数据中的 HTTP(S) 图片地址；缺失或加载失败时显示默认书签图标。加载海报会访问相应网络地址，因此该扩展并非完全离线。

## 本地安装

安装 Raycast 和 Node.js 22.22.2 或更新版本后，在 Seahorse 仓库根目录执行：

```sh
cd raycast-extension
npm ci
npm run dev
```

看到构建成功后，在 Raycast 中搜索 **Search Bookmarks**，选择副标题为 **Seahorse** 的命令。开发命令会持续监听源码改动，按 `Ctrl+C` 可以停止监听。

Raycast 扩展通过本仓库单独安装。Seahorse 的 macOS DMG 可从 [GitHub Releases](https://github.com/SSBun/Seahorse/releases/tag/v1.16.0) 下载。

## 资料库位置与刷新

扩展只读访问 `Data/items.json`。每次打开命令或执行 **Refresh Bookmarks** 时，通过 macOS Foundation 读取 Seahorse 的 `seahorse.storage.customPath` 应用偏好，跟随已配置的自定义目录或 iCloud Drive 目录。未设置自定义目录时，使用 `~/Library/Application Support/Seahorse`。

无需在 Raycast 中另选资料库。旧版的 **Seahorse Library Folder** 设置已移除。自定义资料库读取失败时会显示错误，不会悄悄切回旧的默认库。

刚保存、编辑或删除了书签时，选择 **Refresh Bookmarks** 重新读取。更改 Seahorse 存储位置后，按应用提示重启 Seahorse，再刷新扩展。空结果时检查搜索词；读取失败时检查 macOS 文件访问权限、Seahorse 的存储位置及 `Data/items.json` 是否存在。

## 开发与相关功能

`npm run check` 执行 TypeScript 类型检查，`npm run build` 构建扩展。

Seahorse 的移动端友好 `index.html` 导出是另一项功能，由应用「设置 → 基础」中的完整导出生成；此扩展使用本机资料库 JSON，不读取该 HTML。详见[应用说明](../README_ZH.md)。
