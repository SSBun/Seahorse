from pathlib import Path
import subprocess,shutil,plistlib

repo=Path(__file__).resolve().parents[4]
evidence=Path(__file__).parent
build=Path('/tmp/seahorse-translation-build')
app=Path('/tmp/SeahorseStarBadgePreview.app')
(app/'Contents/MacOS').mkdir(parents=True,exist_ok=True)
resources=app/'Contents/Resources';resources.mkdir(exist_ok=True)
for p in (build/'Build/Products/Debug/Seahorse.app/Contents/Resources').iterdir():
 if p.suffix in ['.lproj','.bundle']:shutil.copytree(p,resources/p.name,dirs_exist_ok=True)
 elif p.suffix in ['.icns','.car']:shutil.copy2(p,resources/p.name)
(app/'Contents/Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier':'com.csl.seahorse.star-badge-preview','CFBundleExecutable':'BadgePreview','CFBundleName':'GitHub Star Badge Preview','CFBundleIconFile':'AppIcon','CFBundlePackageType':'APPL','CFBundleDevelopmentRegion':'en','CFBundleLocalizations':['en','zh-Hans','zh-Hant','ja','ko']}))
source=evidence/'ProbeAboutSettingsView.swift'
source.write_text('@testable import Seahorse\ntypealias UpdateManager = BadgeUpdateFixture\n'+(repo/'Seahorse/Views/Settings/AboutSettingsView.swift').read_text())
args=['swiftc','-swift-version','6','-parse-as-library','-I',str(build/'Build/Products/Debug'),'-F',str(build/'Build/Products/Debug/PackageFrameworks')]
for p in (build/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):args+=['-Xcc','-fmodule-map-file='+str(p)]
for suffix in ['include','Public']:
 for p in (build/'SourcePackages/checkouts').glob('**/'+suffix):args+=['-Xcc','-I'+str(p)]
for p in (build/'SourcePackages/artifacts').glob('**/*.framework'):
 if 'macos' in str(p):args+=['-F',str(p.parent)]
macos=build/'Build/Products/Debug/Seahorse.app/Contents/MacOS'
args += [str(macos/'Seahorse.debug.dylib'),'-Xlinker','-rpath','-Xlinker',str(macos),'-Xlinker','-rpath','-Xlinker',str(macos.parent/'Frameworks'),str(source),str(evidence/'BadgePreview.swift'),'-o',str(app/'Contents/MacOS/BadgePreview')]
with (evidence/'preview-build.log').open('w') as log:r=subprocess.run(args,stdout=log,stderr=log)
print('preview compiler exit',r.returncode)
if r.returncode:raise SystemExit(r.returncode)
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
subprocess.run(['open','-n',str(app),'--args',str(evidence)],check=True)
