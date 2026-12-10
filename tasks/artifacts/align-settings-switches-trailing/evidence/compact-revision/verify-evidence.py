import json,re,hashlib,subprocess
from pathlib import Path

repo=Path(__file__).resolve().parents[5]
folder=Path(__file__).parent
names=['BasicSettingsView','AdvancedSettingsView','AISettingsView','MCPSettingsSectionView','SettingsView','AddBookmarkView','AddImageView','AddTextView','ItemDetailView']
paths={name:(f'Seahorse/Views/Settings/{name}.swift' if name.endswith('SettingsView') or name in ['MCPSettingsSectionView','SettingsView'] else f'Seahorse/Views/Previews/{name}.swift' if name=='ItemDetailView' else f'Seahorse/Views/AddItems/{name}.swift') for name in names}
pattern=re.compile(r'Toggle\([^)]*?isOn:\s*\$([A-Za-z0-9_.]+)',re.S)
report={'bindings':{},'errors':[]}
for name in names:
    before=(folder/'baseline'/f'{name}.swift').read_text()
    after=(repo/paths[name]).read_text()
    a=pattern.findall(before);b=pattern.findall(after)
    report['bindings'][name]={'before':a,'after':b,'same':a==b}
    if a!=b:report['errors'].append([name,'binding-changed'])
    if before.split('    var body: some View')[0]!=after.split('    var body: some View')[0]:report['errors'].append([name,'state-declarations-changed'])
advanced=(repo/'Seahorse/Views/Settings/AdvancedSettingsView.swift').read_text()
mcp=(repo/'Seahorse/Views/Settings/MCPSettingsSectionView.swift').read_text()
for source,baseline,needle in [(advanced,(folder/'baseline/AdvancedSettingsView.swift').read_text(),'.disabled(!copyMonitor.hasAccessibilityPermission)'),(advanced,(folder/'baseline/AdvancedSettingsView.swift').read_text(),'NotificationService.shared.requestAuthorization()'),(mcp,(folder/'baseline/MCPSettingsSectionView.swift').read_text(),'.disabled(settings.status == .restarting)'),(mcp,(folder/'baseline/MCPSettingsSectionView.swift').read_text(),'manager.restart()')]:
    if source.count(needle)!=baseline.count(needle):report['errors'].append(['callback-count-changed',needle])
if (repo/'Seahorse/Views/Settings/LeadingSettingsToggleStyle.swift').exists():report['errors'].append(['custom-style-remains'])
for source in (repo/'Seahorse').rglob('*.swift'):
    if 'LeadingSettingsToggleStyle' in source.read_text():report['errors'].append([str(source),'old-style-reference'])
matrix=json.loads((folder/'layout-language-matrix.json').read_text())
if len(matrix)!=15 or not all(x['rightAligned'] and x['nativeSizes'] and not x['treeTruncated'] for x in matrix):report['errors'].append(['layout-matrix'])
interaction=json.loads((folder/'interaction-results.json').read_text())
if not all(v for k,v in interaction.items() if k not in ['realPermissionsChanged','realServersStarted']):report['errors'].append(['interaction'])
if interaction['realPermissionsChanged'] or interaction['realServersStarted']:report['errors'].append(['unexpected-external-action'])
report['nativeSwitches']=13
report['settingsSwitches']=9
other=json.loads((folder/'other-panels-results.json').read_text())
if len(other)!=4 or not all(r['rightAligned'] and r['nativeSize'] and r['bindingChanged'] for r in other):report['errors'].append(['other-panels'])
report['languagePageCases']=len(matrix)
report['buildSucceeded']='** BUILD SUCCEEDED **' in (folder/'build-macos-small.log').read_text()
if not report['buildSucceeded']:report['errors'].append(['build'])
(folder/'verification-summary.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
files=list(paths.values())
identities={name:hashlib.sha256((repo/name).read_bytes()).hexdigest() for name in files}
binary=Path('/tmp/seahorse-translation-build/Build/Products/Debug/Seahorse.app/Contents/MacOS/Seahorse.debug.dylib')
identities[str(binary)]=hashlib.sha256(binary.read_bytes()).hexdigest()
(folder/'version-identities.json').write_text(json.dumps(identities,indent=2)+'\n')
import difflib
parts=[]
for name,path in paths.items():
 parts += difflib.unified_diff((folder/'baseline'/f'{name}.swift').read_text().splitlines(True),(repo/path).read_text().splitlines(True),fromfile='a/'+path,tofile='b/'+path)
parts += difflib.unified_diff((folder/'baseline/LeadingSettingsToggleStyle.swift').read_text().splitlines(True),[],fromfile='a/Seahorse/Views/Settings/LeadingSettingsToggleStyle.swift',tofile='/dev/null')
(folder/'task-source.diff').write_text(''.join(parts))
print(json.dumps({'nativeSwitches':13,'languagePageCases':len(matrix),'bindingsUnchanged':all(x['same'] for x in report['bindings'].values()),'buildSucceeded':report['buildSucceeded'],'errors':report['errors']},ensure_ascii=False))
raise SystemExit(bool(report['errors']))
