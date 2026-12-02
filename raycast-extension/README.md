# Seahorse 书签搜索

在 macOS 的 Raycast 中运行 **Search Bookmarks**，即可按标题、网址和备注搜索 Seahorse 书签。结果以卡片显示网站图标及标题，网址位于标题下方。回车会在默认浏览器中打开选中的 HTTP 或 HTTPS 链接。动作菜单提供复制网址和刷新操作。

图标优先使用 Seahorse 已保存的网址。若书签没有保存图标，扩展会尝试该网站的 `/favicon.ico`。图标无法加载时，Raycast 会显示占位图。

## 本地安装

安装 Raycast 和 Node.js 22.22.2 或更新版本后，在 Seahorse 仓库根目录执行：

```sh
cd raycast-extension
npm ci
npm run dev
```

看到构建成功后，在 Raycast 中搜索 **Search Bookmarks**，选择副标题为 **Seahorse** 的命令。开发命令会持续监听源码改动，按 `Ctrl+C` 可以停止监听。

## 资料库位置

扩展只读访问本机资料库的 `Data/items.json`，默认使用 `~/Library/Application Support/Seahorse`。如果 Seahorse 使用自定义位置，在 Raycast 的扩展设置中将 **Seahorse Library Folder** 设为包含 `Data` 的 `Seahorse` 文件夹。打开命令时加载书签。刚在 Seahorse 中保存书签时，可以从动作菜单选择 **Refresh Bookmarks**。
