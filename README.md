# native-color-core

The shared C++ soil-colour engine, extracted so **iOS, Android, and the offline
Mac analysis all run the same code** (goal 2a/2b of the colour-pipeline reorg —
see `terraso-mobile-client/docs/color-pipeline-reorg-plan.md`).

Pure C++17, **no third-party deps** (no OpenCV, no libjpeg).

## What's here

| path | what |
|---|---|
| `cpp/` | the engine: `DngParser`, `DngPipeline`, `MedianCut`, `DngDecoderC` (C-ABI the platform bindings call) |
| `macos-cli/` | mac-hosted CLI (`dng-cli-cpp`) — decodes DNG ROIs through the same engine the Android app runs on-device |
| `cmake/` | builds `libcolorcore.a` (static) for Android / iOS |
| `scripts/` | `build-macos-cli.sh`, `build-xcframework.sh`, `build-android.sh` |
| `.github/workflows/release.yml` | on a `v*` tag, builds + publishes the 3 artifacts |

## Scope (step 1)

This holds **only what already lived in `modules/dng-decoder/cpp/`**: DNG decode
(Android Bayer; **not** iPhone ProRAW lossless-JPEG — iOS still uses CIRAWFilter),
chromatic adaptation, and median-cut. WB-correction + Munsell-match are **still in
TS** in the app — moving those here is step 2 and is NOT done yet, so behaviour is
unchanged.

## Consumers

- **terraso-mobile-client**: pins a version; CI pulls the prebuilt
  `ColorCore.xcframework` / Android `.a` (skips the native compile). Local dev can
  build from source (submodule) instead. See the "prebuilt-else-source" pattern in
  the plan doc.
- **soil-color-measurement**: pulls `dng-cli-cpp-macos-arm64` (or builds
  `macos-cli/build.sh`); the offline analysis shells out to it → identical results.

## Build locally

```sh
bash macos-cli/build.sh            # → macos-cli/build/dng-cli-cpp  (Apple Silicon)
ANDROID_NDK_HOME=... scripts/build-android.sh    # → dist/android/<abi>/libcolorcore.a
scripts/build-xcframework.sh       # → dist/ColorCore.xcframework   (needs Xcode)
```

## Versioning

`VERSION` + a matching git tag (`v0.1.0`). Consumers pin the tag; bump deliberately
(this code changes rarely — that's the whole premise behind pulling prebuilt
binaries instead of recompiling per app build).
