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
  cmake -S cmake -B "$b" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_SYSROOT="$sdk" \
    -DCMAKE_IOS_INSTALL_COMBINED=NO
  cmake --build "$b" --config Release
  # locate the produced static lib
  find "$b" -name "libcolorcore.a" | head -1
}

LIB_DEVICE="$(build_arch iphoneos)"
LIB_SIM="$(build_arch iphonesimulator)"

xcodebuild -create-xcframework \
  -library "$LIB_DEVICE"  -headers cpp \
  -library "$LIB_SIM"     -headers cpp \
  -output "$OUT/ColorCore.xcframework"

echo "built $OUT/ColorCore.xcframework"
