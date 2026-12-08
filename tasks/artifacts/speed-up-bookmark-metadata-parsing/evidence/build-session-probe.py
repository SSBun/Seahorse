import subprocess
from pathlib import Path
from shlex import split
import sys

root = Path(sys.argv[1])
products = root / 'Products'
app = products / 'Seahorse.app/Contents'
line = next(line for line in (root / 'build.log').read_text().splitlines()
            if 'builtin-SwiftDriver -- ' in line and '-module-name Seahorse ' in line)
args = split(line)
forwarded = []
for index, (flag, value) in enumerate(zip(args, args[1:])):
    if flag == '-Xcc' and value.startswith(('-fmodule-map-file=', '-I')):
        forwarded.extend([flag, value])
    if flag == '-Xcc' and value == '-ivfsoverlay':
        forwarded.extend(args[index:index+4])
    if flag in ('-I', '-F') and [flag, value] != forwarded[-2:]:
        forwarded.extend([flag, value])
derived = Path.home() / 'Library/Developer/Xcode/DerivedData'
sparkle_framework = next(derived.glob('Seahorse-*/SourcePackages/artifacts/sparkle/Sparkle/Sparkle.xcframework/macos-arm64_x86_64'))
subprocess.run(['swiftc', '-swift-version', '6', *forwarded, '-F', str(sparkle_framework), str(root / 'SessionProbe.swift'),
                str(root / 'SessionBaseline.swift'), str(app / 'MacOS/Seahorse.debug.dylib'),
                '-Xlinker', '-rpath', '-Xlinker', str(app / 'Frameworks'),
                '-Xlinker', '-rpath', '-Xlinker', str(app / 'MacOS'),
                '-o', str(root / 'session-probe')], check=True)
