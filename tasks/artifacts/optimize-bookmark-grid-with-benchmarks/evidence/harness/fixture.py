import json
import pathlib
import sys
import uuid

root = pathlib.Path(sys.argv[1])
data = root / 'Data'
data.mkdir(parents=True, exist_ok=True)

def record_id(value):
    return str(uuid.UUID(int=value)).upper()

def write(name, value):
    (data / name).write_text(json.dumps(value, ensure_ascii=False, sort_keys=True) + '\n')

category_id = record_id(1)
labels = ['swiftui', 'macos', 'performance', 'design', 'developer tools', 'architecture',
          'open source', 'ui engineering', 'concurrency', 'accessibility', '图像处理', '书签工具']
colors = ['#007AFF', '#FF9500', '#34C759', '#AF52DE', '#5AC8FA', '#FF2D55']
tags = [dict(id=record_id(10 + i), name=name, colorHex=colors[i % len(colors)])
        for i, name in enumerate(labels)]
items = []
for row in range(418):
    bookmark_id = record_id(1000 + row)
    url = f'https://example.invalid/resource/{row + 1}'
    bookmark = dict(id=bookmark_id, title=f'Bookmark {row + 1:03d} — Native App Development and Design',
                    url=url, icon='link.circle.fill', categoryId=category_id, isFavorite=row % 11 == 0,
                    addedDate=800000000 - row * 60, isParsed=True,
                    tagIds=[tags[(row + i) % len(tags)]['id'] for i in range(3 + row % 5)])
    if row % 7 != 0:
        bookmark['metadata'] = dict(imageURL=f'http://127.0.0.1:48379/poster-{row % 24:02d}.jpg')
    items.append(dict(id=bookmark_id, itemType='bookmark', bookmark=bookmark))
write('items.json', items)
write('categories.json', [dict(id=category_id, name='All Bookmarks', icon='folder.fill', colorHex='#007AFF')])
write('tags.json', tags)
write('smart-collections.json', [])
write('preferences.json', {})
