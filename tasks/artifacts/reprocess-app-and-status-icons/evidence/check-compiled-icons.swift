import AppKit

let appPath = CommandLine.arguments[1]
guard let bundle = Bundle(path: appPath),
      let status = bundle.image(forResource: "seahorse_icon") else {
    fatalError("编译后的asset catalog无法加载状态栏图标")
}
print("状态栏图标：逻辑尺寸 \(status.size)，模板 \(status.isTemplate)")
precondition(status.size == NSSize(width: 18, height: 18))
precondition(status.isTemplate)
for representation in status.representations {
    print("状态栏representation：\(representation.pixelsWide)×\(representation.pixelsHigh)")
}
guard let iconPath = bundle.path(forResource: "AppIcon", ofType: "icns"),
      let appIcon = NSImage(contentsOfFile: iconPath) else {
    fatalError("构建产物缺少AppIcon.icns")
}
print("应用图标：\(iconPath)")
for representation in appIcon.representations {
    print("应用图标representation：\(representation.pixelsWide)×\(representation.pixelsHigh)")
}
print("编译后的状态栏模板和应用图标可由原生AppKit加载")
