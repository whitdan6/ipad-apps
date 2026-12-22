#!/bin/bash
# Builds build/WhitingGamesFlutter.app for iOS 9.3.5 from an unmodified checkout of the Whiting Games project.
# usage: GAMES=path/to/games FLUTTER=path/to/flutter ENGINE_SRC=.../engine/src SWIFT_563=.../5.6.3 \
#        SWIFT_515_LIBS=.../swift/iphoneos ./build.sh
set -euo pipefail
cd "$(dirname "$0")"
OUT="$ENGINE_SRC/out/ios_release_arm"; SDK="$(cd ../../apps/.sdk && pwd)/iPhoneOS14.5.sdk"
D="$ENGINE_SRC/flutter/prebuilts/macos-arm64/dart-sdk"; CFG="$GAMES/.dart_tool/package_config.json"
NAME=WhitingGamesFlutter; A=build/$NAME.app; B="$PWD/build"
rm -rf build; mkdir -p $A/Frameworks/App.framework build/obj
pkg() { python3 - "$CFG" "$1" <<'P'
import json,sys,os
c=sys.argv[1]
for p in json.load(open(c))['packages']:
    if p['name']==sys.argv[2]:
        u=p['rootUri']; print(u[7:] if u.startswith('file://') else os.path.normpath(os.path.join(os.path.dirname(c),u)))
P
}
CC=(clang -target armv7-apple-ios9.0 -isysroot "$SDK" -mno-thumb -Wno-incompatible-sysroot)
OBJC=("${CC[@]}" -O2 -fobjc-arc -F"$OUT" -Wno-deprecated-declarations -Wno-unguarded-availability-new)

echo "== assets"
(cd "$GAMES/flutter_games" && "$FLUTTER/bin/flutter" build bundle --release --no-pub --asset-dir="$B/flutter_assets" ${TARGET_PLATFORM:+--target-platform=$TARGET_PLATFORM}) > build/assets.log 2>&1 || { tail -30 build/assets.log; exit 1; }
rm -f build/flutter_assets/{kernel_blob.bin,vm_snapshot_data,isolate_snapshot_data}
cp -R build/flutter_assets $A/Frameworks/App.framework/

echo "== Dart"
# What `flutter build ios` would generate: registers the plugins written in Dart.
cat > build/dart_plugin_registrant.dart <<'P'
@pragma('vm:entry-point')
import 'package:path_provider_foundation/path_provider_foundation.dart';
import 'package:url_launcher_ios/url_launcher_ios.dart';

@pragma('vm:entry-point')
class _PluginRegistrant {
  @pragma('vm:entry-point')
  static void register() {
    PathProviderFoundation.registerWith();
    UrlLauncherIOS.registerWith();
  }
}
P
sed -i '' 1d build/dart_plugin_registrant.dart
# objective_c is linked into the app itself, not shipped as its own framework.
cat > build/native_assets.yaml <<'P'
format-version: [1, 0, 0]
native-assets:
  ios_arm:
    package:objective_c/objective_c.dylib: ["process"]
P
ENTRY=package:flutter_games/main.dart; [ -n "${PERF:-}" ] && ENTRY="$PWD/perf.dart"
"$D/bin/dartaotruntime" "$D/bin/snapshots/frontend_server_aot.dart.snapshot" --sdk-root "$OUT/flutter_patched_sdk/" \
  --target=flutter --aot --tfa --target-os ios -Ddart.vm.product=true -DFIREBASE=true -DREMOTE=true --packages="$CFG" \
  --source "file://$B/dart_plugin_registrant.dart" --source package:flutter/src/dart_plugin_registrant.dart \
  -Dflutter.dart_plugin_registrant="file://$B/dart_plugin_registrant.dart" --native-assets "$B/native_assets.yaml" \
  --output-dill build/app.dill "$ENTRY" > build/frontend.log 2>&1 || { tail -30 build/frontend.log; exit 1; }
"$OUT/clang_arm64/gen_snapshot_armv7" --deterministic --snapshot_kind=app-aot-assembly --assembly=build/app.S build/app.dill
"${CC[@]}" -c build/app.S -o build/obj/dart.o
"${CC[@]}" -dynamiclib -install_name @rpath/App.framework/App build/obj/dart.o -o $A/Frameworks/App.framework/App
rm build/app.S build/obj/dart.o

echo "== plugins"
swift_plugin() { # module name, sources...
  local m=$1; shift
  "$SWIFT_563/usr/bin/swiftc" -O -parse-as-library -module-name "$m" -sdk "$SDK" -target armv7-apple-ios9.0 -swift-version 5 \
    -runtime-compatibility-version none -wmo -emit-ir -o build/$m.ll -module-cache-path build/ModuleCache -F"$OUT" \
    -Xcc -Wno-non-modular-include-in-framework-module -Xcc -Wno-error=non-modular-include-in-framework-module "$@" 2> build/$m.log \
    || { grep error: build/$m.log; exit 1; }
  sed -i '' -e 's/^target triple = .*/target triple = "armv7-apple-ios9.0"/' -e 's/+thumb-mode/-thumb-mode/g' build/$m.ll
  "${CC[@]}" -O2 -Wno-override-module -c -x ir build/$m.ll -o build/obj/$m.o
}
# Calls iOS 10's openURL:options:completionHandler:, which the engine's ios9_uikit_compat.mm provides.
swift_plugin url_launcher_ios -Xfrontend -disable-availability-checking "$(pkg url_launcher_ios)"/ios/url_launcher_ios/Sources/url_launcher_ios/*.swift
swift_plugin soundpool "$(pkg soundpool)"/ios/Classes/*.swift
P="$(pkg package_info_plus)/ios/package_info_plus/Sources/package_info_plus"
"${OBJC[@]}" -I"$P/include/package_info_plus" -I"$P/include" -c "$P/FPPPackageInfoPlusPlugin.m" -o build/obj/package_info.o
P="$(pkg objective_c)/src"
find "$P" -name '*.m' -o -name '*.c' | while read -r f; do
  "${OBJC[@]}" -x objective-c -I"$P" -c "$f" -o "build/obj/objc_$(echo "${f#"$P"/}" | tr / _).o"
done
"${OBJC[@]}" -c main.m -o build/obj/main.o

echo "== app"
"${CC[@]}" -fobjc-arc -fobjc-link-runtime -F"$OUT" build/obj/*.o -framework Flutter -framework UIKit -framework Foundation \
  -framework AVFoundation -weak_framework SafariServices -L"$SWIFT_515_LIBS" -Wl,-rpath,@executable_path/Frameworks \
  -Wl,-export_dynamic -o $A/$NAME
cp -R "$OUT/Flutter.framework" $A/Frameworks/; rm -rf $A/Frameworks/Flutter.framework/{Headers,Modules}
strip -x $A/Frameworks/Flutter.framework/Flutter 2>/dev/null
# Swift libraries, followed through their own dependencies.
todo=($A/Frameworks/Flutter.framework/Flutter $A/$NAME)
while [ ${#todo[@]} -gt 0 ]; do
  f=${todo[0]}; todo=("${todo[@]:1}")
  for l in $(otool -L "$f" | grep -o 'libswift[A-Za-z]*\.dylib' | sort -u); do
    [ -e "$A/Frameworks/$l" ] || [ ! -e "$SWIFT_515_LIBS/$l" ] && continue
    lipo "$SWIFT_515_LIBS/$l" -thin armv7 -output "$A/Frameworks/$l"; todo+=("$A/Frameworks/$l")
  done
done
for s in 76 152 120 180; do sips -z $s $s "$GAMES/flutter_games/assets/bird.png" --out $A/Icon-$s.png > /dev/null; done
python3 - $A $NAME <<'P'
import plistlib,sys
a,n=sys.argv[1:]
plistlib.dump(dict(CFBundleExecutable='App',CFBundleIdentifier='io.flutter.flutter.app',CFBundlePackageType='FMWK',CFBundleVersion='1'),open(a+'/Frameworks/App.framework/Info.plist','wb'))
# The bundle ID is the one the project registered with Firebase for Apple devices.
plistlib.dump(dict(CFBundleExecutable=n,CFBundleIdentifier='com.example.flutterGames',CFBundleName='Whiting Games',
  CFBundleDisplayName='Whiting Games',CFBundlePackageType='APPL',CFBundleVersion='1',CFBundleShortVersionString='1.0.0',
  MinimumOSVersion='9.0',LSRequiresIPhoneOS=True,FlutterDeepLinkingEnabled=False,UIDeviceFamily=[1,2],UILaunchStoryboardName='',
  CFBundleIconFiles=['Icon-76.png','Icon-152.png','Icon-120.png','Icon-180.png'],
  CFBundleURLTypes=[dict(CFBundleURLName='app',CFBundleURLSchemes=['whitinggamesflutter'])],
  UISupportedInterfaceOrientations=['UIInterfaceOrientation'+o for o in('Portrait','PortraitUpsideDown','LandscapeLeft','LandscapeRight')]),open(a+'/Info.plist','wb'))
P
find $A -type f \( -name '*.dylib' -o -name App -o -name Flutter -o -name $NAME \) -exec ldid -S {} \;
echo "Thumb functions: $(nm -m $A/$NAME | grep -c Thumb || true)"; du -sh $A
