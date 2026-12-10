import json, re, subprocess, unicodedata
from pathlib import Path

repo=Path(__file__).resolve().parents[4]
evidence=Path(__file__).parent
catalog=json.loads((repo/'Seahorse/Localizable.xcstrings').read_text())['strings']
baseline=json.loads(subprocess.check_output(['git','show','HEAD:Seahorse/Localizable.xcstrings'],cwd=repo))['strings']
languages=['en','zh-Hans','zh-Hant','ja','ko']
pattern=re.compile(r'%(?:(\d+)\$)?[-+ 0#]*\d*(?:\.\d+)?(ll|l|h|z|t|q|L)?([@diuoxXfFeEgGcs%])')
def args(text):
    result={}; pos=0
    for m in pattern.finditer(text):
        if m[3]=='%': continue
        pos+=1; result[int(m[1] or pos)]=(m[2] or '')+m[3]
    return result
errors=[]; changes=[]; untranslated=[]
for key, entry in catalog.items():
    loc=entry.get('localizations',{})
    if set(loc)!=set(languages): errors.append([key,'language-set'])
    for language in languages:
        unit=loc.get(language,{}).get('stringUnit',{})
        value=unit.get('value')
        if value is None or (key.strip() and not value.strip()): errors.append([key,language,'missing'])
        if value is None: continue
        if args(key)!=args(value): errors.append([key,language,'format'])
        if re.search(r'\[\d{4}服\]|新服|ZXQ|浓缩|濃縮|富集|复印检测|影印偵測|API 钥匙|API 鑰匙',value): errors.append([key,language,'corrupt-or-mistranslated'])
        if any(unicodedata.category(c)=='Cf' for c in value): errors.append([key,language,'invisible-control'])
        old=baseline.get(key,{}).get('localizations',{}).get(language,{}).get('stringUnit',{}).get('value')
        if old!=value: changes.append({'key':key,'language':language,'before':old,'after':value})
        if language!='en' and key==value and re.search('[A-Za-z]{3}',key): untranslated.append([key,language])
compiled=set()
for p in Path('/tmp/seahorse-translation-build/Build/Intermediates.noindex/Seahorse.build/Debug/Seahorse.build/Objects-normal/arm64').glob('*.stringsdata'):
    raw=json.loads(p.read_text())
    for table in raw.get('tables',{}).values():
        for entry in table: compiled.add(entry['key'])
missing=sorted(compiled-set(catalog))
report={'keys':len(catalog),'languages':languages,'compiledKeys':len(compiled),'compiledMissing':missing,'errors':errors,'changedValues':len(changes),'changedKeys':len({c['key'] for c in changes}),'unchangedEnglishCandidates':untranslated}
(evidence/'catalog-audit.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
(evidence/'translation-changes.json').write_text(json.dumps(changes,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='unchangedEnglishCandidates'},ensure_ascii=False))
raise SystemExit(bool(errors or missing))
