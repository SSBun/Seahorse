from pathlib import Path
import subprocess,plistlib,shutil,sys

repo=Path(__file__).resolve().parents[4]
evidence=Path(__file__).parent
mode=sys.argv[1] if len(sys.argv)>1 else 'current'
build=Path('/tmp/seahorse-translation-build')
app=Path('/tmp/SeahorseTextDetailProbe.app')
(app/'Contents/MacOS').mkdir(parents=True,exist_ok=True)
resources=app/'Contents/Resources';resources.mkdir(exist_ok=True)
source_resources=build/'Build/Products/Debug/Seahorse.app/Contents/Resources'
for p in source_resources.iterdir():
 if p.suffix in ['.lproj','.bundle']:
  shutil.copytree(p,resources/p.name,dirs_exist_ok=True)
(app/'Contents/Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier':'com.csl.seahorse.text-detail-probe','CFBundleExecutable':'TextDetailProbe','CFBundleName':'Text Detail Probe','CFBundlePackageType':'APPL','CFBundleDevelopmentRegion':'en'}))
args=['swiftc','-swift-version','6','-parse-as-library','-I',str(build/'Build/Products/Debug'),'-F',str(build/'Build/Products/Debug/PackageFrameworks')]
for p in (build/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):args+=['-Xcc','-fmodule-map-file='+str(p)]
for suffix in ['include','Public']:
 for p in (build/'SourcePackages/checkouts').glob('**/'+suffix):args+=['-Xcc','-I'+str(p)]
for p in (build/'SourcePackages/artifacts').glob('**/*.framework'):
 if 'macos' in str(p):args+=['-F',str(p.parent)]
macos=build/'Build/Products/Debug/Seahorse.app/Contents/MacOS'
args+=[str(macos/'Seahorse.debug.dylib'),'-Xlinker','-rpath','-Xlinker',str(macos),'-Xlinker','-rpath','-Xlinker',str(macos.parent/'Frameworks')]
if mode=='actual': sources=[]
elif mode=='baseline': sources=[evidence/'baseline/MarkdownTextEditor.swift',evidence/'baseline/TextDetailContentView.swift']
else: sources=[repo/'Seahorse/Views/Components/MarkdownTextEditor.swift',repo/'Seahorse/Views/Previews/TextDetailContentView.swift']
compiled=[]
for source in sources:
 target=evidence/f'{mode}-{source.name}'
 target.write_text('@testable import Seahorse\n'+source.read_text())
 compiled.append(target)
main=evidence/('ActualDetailProbe.swift' if mode=='actual' else 'TextDetailProbe.swift')
args += [str(p) for p in compiled]+[str(main),'-o',str(app/'Contents/MacOS/TextDetailProbe')]
with (evidence/f'probe-build-{mode}.log').open('w') as log:r=subprocess.run(args,stdout=log,stderr=log)
print('probe compile exit',r.returncode)
if r.returncode:raise SystemExit(r.returncode)
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
subprocess.run(['open','-n','--stdout',str(evidence/'probe-stdout.log'),'--stderr',str(evidence/'probe-stderr.log'),str(app),'--args',str(evidence/f'layout-{mode}.json'),*sys.argv[2:]],check=True)
