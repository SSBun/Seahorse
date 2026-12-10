from pathlib import Path
import json,hashlib,difflib
p=Path(__file__).parent;repo=p.parents[3]
old=json.loads((p/'baseline/Localizable.xcstrings').read_text())['strings'];new=json.loads((repo/'Seahorse/Localizable.xcstrings').read_text())['strings']
assert set(new)-set(old)=={'Star Seahorse on GitHub'}
assert set(old)-set(new)=={'SSBun/Seahorse on GitHub'}
assert not [k for k in old.keys()&new.keys() if old[k]!=new[k]]
assert set(new['Star Seahorse on GitHub']['localizations'])=={'en','zh-Hans','zh-Hant','ja','ko'}
a=(p/'baseline/AboutSettingsView.swift').read_text();b=(repo/'Seahorse/Views/Settings/AboutSettingsView.swift').read_text()
assert a.split('            Link(destination:')[0]==b.split('            Link(destination:')[0]
assert a.count('https://github.com/SSBun/Seahorse')==b.count('https://github.com/SSBun/Seahorse')==1
assert 'Text(verbatim: "GitHub")' in b and 'Text(verbatim: "Star")' in b
assert '.buttonStyle(.plain)' in b and '.accessibilityLabel("Star Seahorse on GitHub")' in b
asset=json.loads((repo/'Seahorse/Assets.xcassets/GitHubMark.imageset/Contents.json').read_text())
assert asset['properties']['template-rendering-intent']=='template'
assert '** BUILD SUCCEEDED **' in (p/'build-c.log').read_text()
cases=json.loads((p/'badge-verification.json').read_text())
assert len(cases['cases'])==5 and all(x['role']=='AXLink' and x['enabled'] and x['frame']['h']==27 for x in cases['cases'])
assert cases['nativeOpenURL']=='https://github.com/SSBun/Seahorse'
files=['Seahorse/Views/Settings/AboutSettingsView.swift','Seahorse/Localizable.xcstrings','Seahorse/Assets.xcassets/GitHubMark.imageset/Contents.json','Seahorse/Assets.xcassets/GitHubMark.imageset/GitHubMark.svg']
(p/'source-identities.json').write_text(json.dumps({f:hashlib.sha256((repo/f).read_bytes()).hexdigest() for f in files},indent=2)+'\n')
(p/'about.diff').write_text(''.join(difflib.unified_diff(a.splitlines(True),b.splitlines(True),fromfile='before/AboutSettingsView.swift',tofile='after/AboutSettingsView.swift')))
print(json.dumps({'buildPassed':True,'languages':5,'nativeRole':'AXLink','onlyExpectedCatalogChanges':True,'unrelatedAboutContentUnchanged':True}))
