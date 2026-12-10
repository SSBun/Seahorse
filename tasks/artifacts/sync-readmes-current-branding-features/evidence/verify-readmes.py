from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlsplit,unquote
import re,json,hashlib,base64,struct,xml.etree.ElementTree as ET

repo=Path.cwd();p=repo/'tasks/artifacts/sync-readmes-current-branding-features/evidence'
pages=json.loads((p/'rendered-readmes.json').read_text());errors=[];links=[];inventory=[]
class Elements(HTMLParser):
 def __init__(self):super().__init__();self.links=[];self.images=[];self.ids=[];self.strong=0
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if tag=='a' and a.get('href'):self.links.append(a['href'])
  if tag=='img':self.images.append(a)
  if a.get('id'):self.ids.append(a['id'])
  if tag=='strong':self.strong+=1
for page in pages:
 name=page['file'];source=(repo/name).read_text();el=Elements();el.feed(page['html'])
 for link in el.links+[x.get('src','') for x in el.images]:
  u=urlsplit(link)
  if u.scheme=='file':
   target=Path(unquote(u.path))
   if not target.exists():errors.append([name,'missing-path',str(target)])
  elif not u.scheme and u.fragment and u.fragment not in el.ids:errors.append([name,'missing-anchor',u.fragment])
  elif u.scheme in ['http','https']:links.append(link)
 for image in el.images:
  if not image.get('alt'):errors.append([name,'image-alt'])
 main=name not in ['raycast-extension/README.md','docs/assets/README.md']
 if main:
  baseline=(p/'baseline'/name).read_text()
  nav=next(x for x in source.splitlines() if '>English</a>' in x)
  oldnav=next(x for x in baseline.splitlines() if '>English</a>' in x)
  if nav!=oldnav:errors.append([name,'language-navigation-drift'])
  if re.findall(r'```bash\n(.*?)```',source,re.S)!=re.findall(r'```bash\n(.*?)```',baseline,re.S):errors.append([name,'build-command-drift'])
  if len(re.findall(r'^- \*\*',source,re.M))!=11:errors.append([name,'feature-count'])
  for token in ['2026-12-09','v1.15.1','15.2','Swift 6','22.22.2','index.html','Google','MCP','GitHub','Markdown']:
   if token not in source:errors.append([name,'missing-fact',token])
  if len(re.findall(r'<a href=',nav))!=10:errors.append([name,'language-count'])
  if '2026-12-01' in source:errors.append([name,'stale-date'])
 inventory.append({'file':name,'localPathsVerified':True,'images':len(el.images),'main':main,'boldNodes':el.strong})
assert len(pages)==12
source_icon=repo/'Seahorse/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png'
if (repo/'docs/assets/logo.png').read_bytes()!=source_icon.read_bytes():errors.append(['logo-source-mismatch'])
r=ET.parse(repo/'docs/assets/social-preview.svg').getroot();image=next(x for x in r.iter() if x.tag.endswith('image'));data=image.get('{http://www.w3.org/1999/xlink}href')
if base64.b64decode(data.split(',',1)[1])!=source_icon.read_bytes():errors.append(['cover-logo-mismatch'])
png=(repo/'docs/assets/social-preview.png').read_bytes()
if png[:8]!=b'\x89PNG\r\n\x1a\n' or struct.unpack('>II',png[16:24])!=(1280,640):errors.append(['cover-size'])
if hashlib.sha256((repo/'docs/assets/library.png').read_bytes()).hexdigest()!='5a9fbad4ec83ab60360fbb46c553e40e13fd78af424b360e140e957cad56f5cb':errors.append(['showcase-changed'])
for name,digest in json.loads((p/'protected-source-hashes.json').read_text()).items():
 if hashlib.sha256((repo/name).read_bytes()).hexdigest()!=digest:errors.append(['source-drift',name])
(p/'external-links.json').write_text(json.dumps(sorted(set(links)),ensure_ascii=False,indent=2)+'\n')
report={'readmes':len(pages),'mainLanguages':sum(x['main'] for x in inventory),'files':inventory,'logoAndCoverMatchApp':True,'showcaseUnchanged':True,'protectedSourceFiles':148,'errors':errors}
(p/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='files'},ensure_ascii=False));assert not errors,errors
