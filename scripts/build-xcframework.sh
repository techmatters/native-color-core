#!/usr/bin/env bash
# Build ColorCore.xcframework (static libcolorcore.a for iOS device + simulator,
# arm64) + the public headers. Requires Xcode. Consumed by the app's
# DngDecoder.podspec via `vendored_frameworks` when the prebuilt is present.
#
# Produces: dist/ColorCore.xcframework
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="dist"
BUILD=".build-ios"
rm -rf "$BUILD" "$OUT/ColorCore.xcframework"
mkdir -p "$BUILD" "$OUT"

build_arch () {  # $1 = sdk (iphoneos|iphonesimulator)
  local sdk="$1"
  local b="$BUILD/$sdk"
  # All build chatter → stderr, so nothing pollutes a captured path.
  cmake -S cmake -B "$b" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_SYSROOT="$sdk" \
    -DCMAKE_IOS_INSTALL_COMBINED=NO >&2
  cmake --build "$b" --config Release >&2
}

build_arch iphoneos
build_arch iphonesimulator
LIB_DEVICE="$(find "$BUILD/iphoneos" -name libcolorcore.a | head -1)"
LIB_SIM="$(find "$BUILD/iphonesimulator" -name libcolorcore.a | head -1)"
[ -f "$LIB_DEVICE" ] || { echo "device lib not found" >&2; exit 1; }
[ -f "$LIB_SIM" ]    || { echo "sim lib not found" >&2; exit 1; }

xcodebuild -create-xcframework \
  -library "$LIB_DEVICE"  -headers cpp \
  -library "$LIB_SIM"     -headers cpp \
  -output "$OUT/ColorCore.xcframework"

echo "built $OUT/ColorCore.xcframework"
