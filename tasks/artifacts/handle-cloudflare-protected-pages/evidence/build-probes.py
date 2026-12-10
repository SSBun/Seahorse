from pathlib import Path
import json
import plistlib
import shutil
import subprocess
import tempfile
import sys

repo = Path(__file__).resolve().parents[4]
evidence = Path(__file__).parent
build = evidence / 'DerivedData'
shared = Path('/Users/caishilin/Library/Developer/Xcode/DerivedData/Seahorse-dydvgizysvcxvyhemdkpsikgkgft/SourcePackages')
products = build / 'Build/Products/Debug'
app_binary = products / 'Seahorse.app/Contents/MacOS'
common = ['swiftc', '-swift-version', '6', '-parse-as-library', '-I', str(products), '-F', str(products/'PackageFrameworks')]
for p in (build/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):
    common += ['-Xcc', '-fmodule-map-file=' + str(p)]
for suffix in ['include', 'Public']:
    for p in (shared/'checkouts').glob('**/' + suffix):
        common += ['-Xcc', '-I' + str(p)]
for p in (shared/'artifacts').glob('**/*.framework'):
    if 'macos' in str(p):
        common += ['-F', str(p.parent)]
common += [str(app_binary/'Seahorse.debug.dylib'), '-Xlinker', '-rpath', '-Xlinker', str(app_binary),
           '-Xlinker', '-rpath', '-Xlinker', str(app_binary.parent/'Frameworks')]

apps = json.loads((evidence/'probe-apps.json').read_text()) if (evidence/'probe-apps.json').exists() else {}
for name in (sys.argv[1:] or ['AccessPipelineProbe', 'BrowserAccessProbe', 'WebAccessPreview']):
    source = evidence / (name + '.swift')
    if not source.exists():
        continue
    app = Path(tempfile.mkdtemp(prefix='seahorse-web-access-')) / (name + '.app')
    (app/'Contents/MacOS').mkdir(parents=True)
    resources = app/'Contents/Resources'
    resources.mkdir()
    for p in (products/'Seahorse.app/Contents/Resources').glob('*.lproj'):
        shutil.copytree(p, resources/p.name)
    info = {'CFBundleIdentifier': 'local.seahorse.' + name.lower(), 'CFBundleExecutable': name,
            'CFBundleName': name, 'CFBundlePackageType': 'APPL', 'CFBundleDevelopmentRegion': 'en',
            'CFBundleLocalizations': ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko'],
            'NSAppTransportSecurity': {'NSAllowsArbitraryLoads': True, 'NSAllowsArbitraryLoadsInWebContent': True}}
    (app/'Contents/Info.plist').write_bytes(plistlib.dumps(info))
    with (evidence/(name+'-build.log')).open('w') as log:
        result = subprocess.run(common + [str(source), '-o', str(app/'Contents/MacOS'/name)], stdout=log, stderr=subprocess.STDOUT)
    print(name, 'compiler', result.returncode, flush=True)
    if result.returncode:
        raise SystemExit(result.returncode)
    subprocess.run(['codesign', '--force', '--sign', '-', str(app)], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    apps[name] = str(app)
(evidence/'probe-apps.json').write_text(json.dumps(apps, indent=2) + '\n')
