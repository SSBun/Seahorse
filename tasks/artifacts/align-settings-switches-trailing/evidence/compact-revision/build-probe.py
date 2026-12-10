from pathlib import Path
import subprocess,shutil,plistlib,sys

repo=Path(__file__).resolve().parents[5]
evidence=Path(__file__).parent
build=Path('/tmp/seahorse-translation-build')
app=Path('/tmp/SeahorseNativeSettingsProbe.app')
(app/'Contents/MacOS').mkdir(parents=True,exist_ok=True)
resources=app/'Contents/Resources';resources.mkdir(exist_ok=True)
for p in (build/'Build/Products/Debug/Seahorse.app/Contents/Resources').iterdir():
 if p.suffix in ['.lproj','.bundle']:shutil.copytree(p,resources/p.name,dirs_exist_ok=True)
(app/'Contents/Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier':'com.csl.seahorse.native-settings-probe','CFBundleExecutable':'NativeSettingsProbe','CFBundleName':'Native Settings Probe','CFBundlePackageType':'APPL','CFBundleDevelopmentRegion':'en','CFBundleLocalizations':['en','zh-Hans','zh-Hant','ja','ko']}))
# 只替换复制监听服务以控制权限分支；视图布局与回调源码保持原样，不触发系统权限。
advanced=evidence/'ProbeAdvancedSettingsView.swift'
advanced.write_text('@testable import Seahorse\ntypealias CopyMonitor = ProbeCopyMonitor\n'+(repo/'Seahorse/Views/Settings/AdvancedSettingsView.swift').read_text())
args=['swiftc','-swift-version','6','-parse-as-library','-I',str(build/'Build/Products/Debug'),'-F',str(build/'Build/Products/Debug/PackageFrameworks')]
for p in (build/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):args+=['-Xcc','-fmodule-map-file='+str(p)]
for suffix in ['include','Public']:
 for p in (build/'SourcePackages/checkouts').glob('**/'+suffix):args+=['-Xcc','-I'+str(p)]
for p in (build/'SourcePackages/artifacts').glob('**/*.framework'):
 if 'macos' in str(p):args+=['-F',str(p.parent)]
macos=build/'Build/Products/Debug/Seahorse.app/Contents/MacOS'
args += [str(macos/'Seahorse.debug.dylib'),'-Xlinker','-rpath','-Xlinker',str(macos),'-Xlinker','-rpath','-Xlinker',str(macos.parent/'Frameworks'),str(advanced),str(evidence/'NativeSettingsProbe.swift'),'-o',str(app/'Contents/MacOS/NativeSettingsProbe')]
with (evidence/'probe-build.log').open('w') as log:r=subprocess.run(args,stdout=log,stderr=log)
print('probe compiler exit',r.returncode)
if r.returncode:raise SystemExit(r.returncode)
subprocess.run(['codesign','--force','--sign','-',str(app)],check=True)
subprocess.run(['open','-n',str(app),'--args',str(evidence),*sys.argv[1:]],check=True)
