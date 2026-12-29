#!/usr/bin/env bash
# Build per-ABI static libcolorcore.a for Android. Requires ANDROID_NDK_HOME
# (or ANDROID_NDK_ROOT). Consumed by the app module's CMakeLists via an
# add_library(... STATIC IMPORTED) when the prebuilt is present.
#
# ABIs match the app (we narrowed CI to these two — see
# color-pipeline-reorg-plan.md / app.config.ts buildArchs).
# Produces: dist/android/<abi>/libcolorcore.a  (+ dist/android/include)
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_NDK_HOME:=${ANDROID_NDK_ROOT:-}}"
[ -n "$ANDROID_NDK_HOME" ] || { echo "set ANDROID_NDK_HOME" >&2; exit 1; }

ABIS=(arm64-v8a armeabi-v7a)
API=26                     # matches app minSdkVersion
OUT="dist/android"
rm -rf "$OUT"; mkdir -p "$OUT/include"
cp cpp/*.h cpp/*.hpp "$OUT/include/"

for abi in "${ABIS[@]}"; do
  b=".build-android/$abi"
  cmake -S cmake -B "$b" \
    -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$abi" \
    -DANDROID_PLATFORM="android-$API" \
    -DCMAKE_BUILD_TYPE=Release
  cmake --build "$b"
  mkdir -p "$OUT/$abi"
  cp "$(find "$b" -name libcolorcore.a | head -1)" "$OUT/$abi/libcolorcore.a"
  echo "built $OUT/$abi/libcolorcore.a"
done
