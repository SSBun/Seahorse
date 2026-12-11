from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import json
import hashlib

root = Path(__file__).parent
styles = [('01-minimal', '01 Minimal'), ('02-swiss', '02 Swiss Grid'), ('03-paper', '03 Paper Editorial'), ('04-ocean', '04 Deep Ocean'), ('05-retro', '05 Retro Print'), ('06-material', '06 3D Materials')]
board = Image.new('RGB', (1600, 1390), '#eeeeea')
draw = ImageDraw.Draw(board)
font = ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc', 25)
manifest = []
for n, (folder, label) in enumerate(styles):
    path = next((root / folder).rglob('*.png'))
    image = Image.open(path)
    manifest.append({'style': label, 'original': str(path.relative_to(root)), 'size': list(image.size), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
    image.resize((1280, 640), Image.Resampling.LANCZOS).save(root / (folder + '.png'))
    x, y = 20 + (n % 2) * 800, 20 + (n // 2) * 460
    draw.text((x, y), label, font=font, fill='#18232b')
    board.paste(image.resize((760, 380), Image.Resampling.LANCZOS), (x, y + 45))
board.save(root / 'comparison.jpg', quality=94)
(root / 'manifest.json').write_text(json.dumps(manifest, indent=2))
print(json.dumps(manifest, indent=2))
