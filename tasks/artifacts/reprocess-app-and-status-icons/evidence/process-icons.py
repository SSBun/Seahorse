#!/usr/bin/env python3
"""从用户提供的原图生成Seahorse图标候选，不修改原图或应用代码。"""
from pathlib import Path
import hashlib
import json
import subprocess

WORKSPACE = Path(__file__).resolve().parents[4]
OUTPUT = Path(__file__).resolve().parent / "generated"
OUTPUT.mkdir(parents=True, exist_ok=True)
APP_SOURCE = Path("/Users/caishilin/Downloads/Seahorse.png")
STATUS_SOURCE = Path("/Users/caishilin/Downloads/ChatGPT 图像 2026年12月8日 10_52_52-2.png")


def magick(*args):
    subprocess.run(["magick", *map(str, args)], check=True)


# 保留原图色彩，从已有有效范围裁出图标面板。
magick(APP_SOURCE, "-crop", "1792x1792+128+128", "+repage", OUTPUT / "app-tile.png")
magick("-size", "1792x1792", "xc:black", "-fill", "white", "-draw",
       "roundrectangle 0,0,1791,1791 440,440", "-alpha", "off", OUTPUT / "app-mask.png")
magick(OUTPUT / "app-tile.png", OUTPUT / "app-mask.png", "-compose", "CopyOpacity", "-composite",
       "-compose", "Over", "-filter", "Lanczos", "-resize", "864x864", "-background", "none", "-gravity", "center",
       "-extent", "1024x1024", "PNG32:" + str(OUTPUT / "app-master.png"))

catalog = WORKSPACE / "Seahorse/Assets.xcassets/AppIcon.appiconset/Contents.json"
for image in json.loads(catalog.read_text())["images"]:
    name = image["filename"]
    size = int(image["size"].split("x")[0]) * int(image.get("scale", "1x")[:-1])
    if image.get("platform") == "ios":
        # iOS自行遮罩圆角，其图标必须不透明且满版。
        magick(OUTPUT / "app-tile.png", "-resize", f"{size}x{size}", "-alpha", "off",
               "PNG24:" + str(OUTPUT / name))
    else:
        magick(OUTPUT / "app-master.png", "-filter", "Lanczos", "-resize", f"{size}x{size}",
               "PNG32:" + str(OUTPUT / name))

# 使用源alpha，清除毛刺，修整原有椭圆眼睛洞；不使用黑白色键抠图。
magick(STATUS_SOURCE, "-alpha", "extract", "-threshold", "50%",
       "-morphology", "Open", "Disk:4", "-morphology", "Close", "Disk:3",
       "-fill", "white", "-draw", "ellipse 620,624 59,81 0,360",
       "-fill", "black", "-draw", "ellipse 620,624 50,72 0,360",
       "-trim", "+repage", OUTPUT / "status-mask.png")
for scale in [1, 2, 3]:
    canvas = 18 * scale
    content = 16 * scale
    name = "seahorse_icon" + (f"@{scale}x" if scale > 1 else "") + ".png"
    mask = OUTPUT / f"status-alpha-{scale}x.png"
    magick(OUTPUT / "status-mask.png", "-filter", "Lanczos", "-resize", f"{content}x{content}",
           "-background", "black", "-gravity", "center", "-extent", f"{canvas}x{canvas}", mask)
    magick("-size", f"{canvas}x{canvas}", "xc:black", mask, "-compose", "CopyOpacity", "-composite",
           "PNG32:" + str(OUTPUT / name))

# 透明高分辨率母版，便于以后重新导出不同倍率。
magick(OUTPUT / "status-mask.png", "-filter", "Lanczos", "-resize", "910x910",
       "-background", "black", "-gravity", "center", "-extent", "1024x1024", OUTPUT / "status-master-alpha.png")
magick("-size", "1024x1024", "xc:black", OUTPUT / "status-master-alpha.png", "-compose", "CopyOpacity",
       "-composite", "PNG32:" + str(OUTPUT / "status-master.png"))

# 在明暗底上展示轮廓；此图是合成预览，不是GUI实测截图。
magick(OUTPUT / "app-master.png", "-resize", "512x512", OUTPUT / "app-preview.png")
magick("-size", "1024x512", "xc:#e9e9ed", "-fill", "#202124", "-draw", "rectangle 512,0,1023,511",
       OUTPUT / "app-preview.png", "-geometry", "+0+0", "-compose", "Over", "-composite",
       OUTPUT / "app-preview.png", "-geometry", "+512+0", "-compose", "Over", "-composite",
       OUTPUT / "app-light-dark.png")
magick(OUTPUT / "status-mask.png", "-filter", "Lanczos", "-resize", "192x192",
       "-background", "black", "-gravity", "center", "-extent", "216x216",
       OUTPUT / "status-preview-alpha.png")
magick("-size", "216x216", "xc:#f5f5f5", OUTPUT / "status-preview-alpha.png", "-compose", "CopyOpacity",
       "-composite", OUTPUT / "status-white.png")
magick("-size", "216x216", "xc:#202124", OUTPUT / "status-preview-alpha.png", "-compose", "CopyOpacity",
       "-composite", OUTPUT / "status-black.png")
magick("-size", "640x280", "xc:#f0f0f2", "-fill", "#202124", "-draw", "rectangle 320,0,639,279",
       OUTPUT / "status-black.png", "-geometry", "+52+24", "-compose", "Over", "-composite",
       OUTPUT / "status-white.png", "-geometry", "+372+24", "-compose", "Over", "-composite",
       OUTPUT / "status-light-dark.png")

(OUTPUT.parent / "source-identities.json").write_text(json.dumps([
    {"path": str(path), "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
    for path in [APP_SOURCE, STATUS_SOURCE]
], ensure_ascii=False, indent=2) + "\n")
print(OUTPUT)
