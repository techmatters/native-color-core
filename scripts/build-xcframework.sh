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
# Minimum iOS version the objects are compiled for. Must be <= every consumer's
# deployment target, else `ld` warns "object file was built for newer iOS
# version than being linked". Matches terraso-mobile-client's ios.deploymentTarget.
IOS_MIN="${IOS_MIN:-16.4}"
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
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$IOS_MIN" \
    -DCMAKE_IOS_INSTALL_COMBINED=NO >&2
  cmake --build "$b" --config Release >&2
}

build_arch iphoneos
build_arch iphonesimulator
LIB_DEVICE="$(find "$BUILD/iphoneos" -name libcolorcore.a | head -1)"
LIB_SIM="$(find "$BUILD/iphonesimulator" -name libcolorcore.a | head -1)"
[ -f "$LIB_DEVICE" ] || { echo "device lib not found" >&2; exit 1; }
[ -f "$LIB_SIM" ]    || { echo "sim lib not found" >&2; exit 1; }

# Headers-only dir: -headers cpp would otherwise copy the .cpp into the
# framework's Headers/ too. Consumers only need the .h/.hpp.
HDRS="$BUILD/headers"; rm -rf "$HDRS"; mkdir -p "$HDRS"
cp cpp/*.h cpp/*.hpp "$HDRS"/

xcodebuild -create-xcframework \
  -library "$LIB_DEVICE"  -headers "$HDRS" \
  -library "$LIB_SIM"     -headers "$HDRS" \
  -output "$OUT/ColorCore.xcframework"

echo "built $OUT/ColorCore.xcframework"
