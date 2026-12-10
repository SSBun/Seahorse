from pathlib import Path
import subprocess, plistlib, shutil

repo = Path(__file__).resolve().parents[4]
evidence = Path(__file__).parent
build = Path('/tmp/seahorse-translation-build')
app = Path('/tmp/SeahorseTranslationPreview.app')
(app/'Contents/MacOS').mkdir(parents=True, exist_ok=True)
resources = app/'Contents/Resources'
resources.mkdir(exist_ok=True)
source_resources = build/'Build/Products/Debug/Seahorse.app/Contents/Resources'
for p in source_resources.glob('*.lproj'):
    shutil.copytree(p,resources/p.name,dirs_exist_ok=True)
plist = {'CFBundleIdentifier':'com.csl.seahorse.translation-preview','CFBundleExecutable':'TranslationPreview','CFBundleName':'Translation Preview','CFBundlePackageType':'APPL','CFBundleDevelopmentRegion':'en','CFBundleLocalizations':['en','zh-Hans','zh-Hant','ja','ko']}
(app/'Contents/Info.plist').write_bytes(plistlib.dumps(plist))
args=['swiftc','-swift-version','6','-parse-as-library','-I',str(build/'Build/Products/Debug'),'-F',str(build/'Build/Products/Debug/PackageFrameworks')]
for p in (build/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):
    args+=['-Xcc','-fmodule-map-file='+str(p)]
for suffix in ['include','Public']:
    for p in (build/'SourcePackages/checkouts').glob('**/'+suffix): args+=['-Xcc','-I'+str(p)]
for p in (build/'SourcePackages/artifacts').glob('**/*.framework'):
    if 'macos' in str(p): args+=['-F',str(p.parent)]
macos=build/'Build/Products/Debug/Seahorse.app/Contents/MacOS'
args += [str(macos/'Seahorse.debug.dylib'),'-Xlinker','-rpath','-Xlinker',str(macos),'-Xlinker','-rpath','-Xlinker',str(macos.parent/'Frameworks'),str(evidence/'TranslationPreview.swift'),'-o',str(app/'Contents/MacOS/TranslationPreview')]
with (evidence/'preview-build.log').open('w') as log:
    result=subprocess.run(args,stdout=log,stderr=log)
print('preview compiler exit', result.returncode)
if result.returncode: raise SystemExit(result.returncode)
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
subprocess.run(['open','-n',str(app),'--args',str(evidence/'error-language-matrix.json')],check=True)
print(app)
