#!/bin/bash
set -euo pipefail
perf_root=${SEAHORSE_GRID_EXPERIMENT_DIR:-/tmp/seahorse-grid-perf.pIQRnm}
packages_root=${SEAHORSE_GRID_EXPERIMENT_PACKAGES:-/Users/caishilin/Library/Developer/Xcode/DerivedData/Seahorse-dydvgizysvcxvyhemdkpsikgkgft/SourcePackages}
variant=$1
xcodebuild -project "$perf_root/source/Seahorse.xcodeproj" -scheme Seahorse -configuration Release -destination 'platform=macOS,arch=arm64' -derivedDataPath "$perf_root/derived" -clonedSourcePackagesDirPath "$packages_root" -disableAutomaticPackageResolution -skipPackageUpdates CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO PRODUCT_BUNDLE_IDENTIFIER=com.csl.cool.SeahorseGridExperiment build
products="$perf_root/derived/Build/Products/Release"
mkdir -p "$perf_root/$variant"
rsync -a "$products/Seahorse.app" "$products/Seahorse.app.dSYM" "$perf_root/$variant/"
/usr/libexec/PlistBuddy -c 'Add :CFBundleDisplayName string Seahorse Grid Experiment' "$perf_root/$variant/Seahorse.app/Contents/Info.plist"
codesign --force --sign - --entitlements "$perf_root/debug.entitlements" "$perf_root/$variant/Seahorse.app"
