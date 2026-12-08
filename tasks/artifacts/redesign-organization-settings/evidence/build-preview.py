from pathlib import Path
import subprocess
root=Path('/tmp/seahorse-settings-build')
args=['swiftc','-swift-version','6','-parse-as-library','-I',str(root/'Build/Products/Debug'),'-F',str(root/'Build/Products/Debug/PackageFrameworks')]
for p in (root/'Build/Intermediates.noindex/GeneratedModuleMaps').glob('*.modulemap'):
 args+=['-Xcc','-fmodule-map-file='+str(p)]
for suffix in ['include','Public']:
 for p in (root/'SourcePackages/checkouts').glob('**/'+suffix): args+=['-Xcc','-I'+str(p)]
for p in (root/'SourcePackages/artifacts').glob('**/*.framework'):
 if 'macos' in str(p): args+=['-F',str(p.parent)]
args+=['-L',str(root/'Build/Products/Debug/Seahorse.app/Contents/MacOS'),str(root/'Build/Products/Debug/Seahorse.app/Contents/MacOS/Seahorse.debug.dylib'),'-Xlinker','-rpath','-Xlinker',str(root/'Build/Products/Debug/Seahorse.app/Contents/MacOS'),'-Xlinker','-rpath','-Xlinker',str(root/'Build/Products/Debug/Seahorse.app/Contents/Frameworks')]
args += [str(p) for p in Path('/tmp/seahorse-organization-baseline').glob('*Preview*.swift')]
args+=['-o','/tmp/seahorse-organization-baseline/OrganizationPreview']
with open('/tmp/seahorse-organization-preview-build.log','w') as log:
 result=subprocess.run(args,stdout=log,stderr=log)
print('preview compile exit',result.returncode)
