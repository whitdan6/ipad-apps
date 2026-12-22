#!/bin/bash
# Builds Flutter9.app: a UIKit app + Flutter.framework + Swift runtime + a Dart AOT snapshot.
# usage: ENGINE_SRC=... SWIFT_515_LIBS=... FLUTTER=path/to/flutter [PACKAGES=package_config.json] ./build-app.sh test/counter.dart
set -euo pipefail
cd "$(dirname "$0")"
SRC="$ENGINE_SRC"; OUT="$SRC/out/ios_release_arm"; SW="$SWIFT_515_LIBS"
SDK=../../apps/.sdk/iPhoneOS14.5.sdk; D=$SRC/flutter/prebuilts/macos-arm64/dart-sdk
A=build/Flutter9.app; rm -rf build; mkdir -p $A/Frameworks/App.framework/flutter_assets
"$D/bin/dartaotruntime" "$D/bin/snapshots/frontend_server_aot.dart.snapshot" --sdk-root "$OUT/flutter_patched_sdk/" \
  --target=flutter --aot --tfa --target-os ios -Ddart.vm.product=true ${PACKAGES:+--packages="$PACKAGES"} \
  --output-dill build/app.dill "${1:-test/counter.dart}" > build/frontend.log || { cat build/frontend.log; exit 1; }
"$OUT/clang_arm64/gen_snapshot_armv7" --deterministic --snapshot_kind=app-aot-assembly --assembly=build/app.S build/app.dill
CC=(clang -target armv7-apple-ios9.0 -isysroot "$SDK" -mno-thumb -Wno-incompatible-sysroot)
"${CC[@]}" -c build/app.S -o build/app.o
"${CC[@]}" -dynamiclib -install_name @rpath/App.framework/App build/app.o -o $A/Frameworks/App.framework/App
"${CC[@]}" -fobjc-arc -fobjc-link-runtime -Wno-deprecated-declarations -F"$OUT" test/main.m test/abi.c -framework Flutter -framework UIKit -framework Foundation \
  -Wl,-rpath,@executable_path/Frameworks -o $A/Flutter9
cp -R "$OUT/Flutter.framework" $A/Frameworks/; rm -rf $A/Frameworks/Flutter.framework/{Headers,Modules}
strip -x $A/Frameworks/Flutter.framework/Flutter 2>/dev/null
# Swift libraries, followed through their own dependencies.
todo=($A/Frameworks/Flutter.framework/Flutter)
while [ ${#todo[@]} -gt 0 ]; do
  f=${todo[0]}; todo=("${todo[@]:1}")
  for l in $(otool -L "$f" | grep -o 'libswift[A-Za-z]*\.dylib' | sort -u); do
    [ -e "$A/Frameworks/$l" ] || [ ! -e "$SW/$l" ] && continue
    lipo "$SW/$l" -thin armv7 -output "$A/Frameworks/$l"; todo+=("$A/Frameworks/$l")
  done
done
# Assets: the icon font, and an empty asset manifest (an encoded empty map).
FA=$A/Frameworks/App.framework/flutter_assets; mkdir -p $FA/fonts
cp "$FLUTTER"/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf $FA/fonts/
echo '[{"family":"MaterialIcons","fonts":[{"asset":"fonts/MaterialIcons-Regular.otf"}]}]' > $FA/FontManifest.json
printf '\x0d\x00' > $FA/AssetManifest.bin
plist() { printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0"><dict>%s</dict></plist>\n' "$1"; }
k() { echo "<key>$1</key><string>$2</string>"; }
plist "$(k CFBundleExecutable App)$(k CFBundleIdentifier io.flutter.flutter.app)$(k CFBundlePackageType FMWK)$(k CFBundleVersion 1)" > $A/Frameworks/App.framework/Info.plist
plist "$(k CFBundleExecutable Flutter9)$(k CFBundleIdentifier dev.flutter9.test)$(k CFBundleName Flutter9)$(k CFBundleDisplayName Flutter9)$(k CFBundlePackageType APPL)$(k CFBundleVersion 1)$(k MinimumOSVersion 9.0)<key>LSRequiresIPhoneOS</key><true/><key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array><key>CFBundleURLTypes</key><array><dict>$(k CFBundleURLName t)<key>CFBundleURLSchemes</key><array><string>flutter9</string></array></dict></array><key>UISupportedInterfaceOrientations</key><array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>" > $A/Info.plist
find $A -type f \( -name '*.dylib' -o -name App -o -name Flutter -o -name Flutter9 \) -exec ldid -S {} \;
du -sh $A; ls $A/Frameworks
