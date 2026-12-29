# Wiring consumers to native-color-core

Step-1 wiring, **ready to apply once native-color-core is hosted** (pushed to a
GitHub repo so CI/others can pull it). Nothing here has been applied to the
consumer repos yet — the core extraction is done + verified; this is the
follow-on that touches the native builds and so needs a native build to confirm.

## Prerequisite

Push native-color-core to GitHub (e.g. `techmatters/native-color-core`), tag
`v0.1.0`, let `release.yml` publish the 3 artifacts. Set `NATIVE_CORE_REPO` if the
slug differs from the default in `fetch-native-core.sh`.

## terraso-mobile-client

1. **Delete the vendored core source** (now upstream):
   `dev-client/modules/dng-decoder/cpp/*` — the 4 `.cpp` + 4 headers.
2. **Pin + fetch:**
   - add `dev-client/native-core.version` containing `v0.1.0`
   - add `dev-client/scripts/fetch-native-core.sh` (this dir's copy)
   - `postinstall` → also run `node scripts/fix-duplicate-react.js && bash scripts/fetch-native-core.sh`
   - gitignore `dev-client/vendor/`
3. **Android** `modules/dng-decoder/android/CMakeLists.txt` — replace the
   `file(GLOB ENGINE_SOURCES "../cpp/*.cpp")` + its `add_library` with:
   ```cmake
   set(VENDOR ${CMAKE_SOURCE_DIR}/../../../vendor/native-color-core)
   if(EXISTS ${VENDOR}/android/${ANDROID_ABI}/libcolorcore.a)
     add_library(colorcore STATIC IMPORTED)
     set_target_properties(colorcore PROPERTIES IMPORTED_LOCATION
       ${VENDOR}/android/${ANDROID_ABI}/libcolorcore.a)
     set(CORE_INCLUDE ${VENDOR}/android/include)
   else()                                   # source fallback (submodule / NATIVE_CORE_SRC=1)
     file(GLOB ENGINE_SOURCES ${VENDOR}/cpp/*.cpp)
     add_library(colorcore STATIC ${ENGINE_SOURCES})
     set(CORE_INCLUDE ${VENDOR}/cpp)
   endif()
   ```
   Then build the module lib against it:
   `target_link_libraries(${PACKAGE_NAME} ... colorcore)` and
   `include_directories(${CORE_INCLUDE})` (drop the old `"../cpp"`).
   The thin binding (`cpp-adapter.cpp`, `DngDecoderJni.cpp`) stays — it just
   `#include`s the C-ABI header from `${CORE_INCLUDE}`.
4. **iOS** `modules/dng-decoder/DngDecoder.podspec` — if the vendored xcframework
   is present, use it; else keep compiling the source:
   ```ruby
   vendor = File.join(__dir__, "..", "..", "vendor", "native-color-core")
   xcf = File.join(vendor, "ColorCore.xcframework")
   if File.directory?(xcf)
     s.vendored_frameworks = (Array(s.vendored_frameworks) << "../../vendor/native-color-core/ColorCore.xcframework")
     # drop ../cpp/*.cpp from s.source_files; keep the Swift/.mm bindings
   else
     # source fallback: s.source_files keeps globbing vendor/native-color-core/cpp
   end
   s.pod_target_xcconfig ||= {}
   # header search path → vendor/native-color-core/cpp (both modes)
   ```
   The Swift bridge stays and `#include`s the C-ABI header from the same path.
5. **CI** (`build-shared-android.yml` / iOS): add a "Fetch native core" step
   running `fetch-native-core.sh` **and cache** `dev-client/vendor/native-color-core`
   keyed on `native-core.version`. Cache hit ⇒ the Android/iOS build links the
   prebuilt `.a`/`.xcframework` and **skips the NDK/CMake compile of the core**.
6. **Verify:** `npm run prebuild` + a local iOS AND Android build; capture a RAW
   on each; confirm `raw_linear_rgb`/dominant match the pre-change values (and the
   mac CLI) bit-for-bit.

### Local core development
Put a submodule (or symlink) source checkout at
`dev-client/vendor/native-color-core`, or export `NATIVE_CORE_SRC=1`. The if/else
falls back to compiling from source, so you can edit the core and rebuild the app
without cutting a release.

## soil-color-measurement

1. `make native` → `bash tools/fetch-native-cli.sh` that pulls
   `dng-cli-cpp-macos-arm64` from the pinned release into `vendor/` (or builds
   `macos-cli/build.sh` from a source checkout).
2. Repoint `analysis/decode.py` (currently the munsell tree's
   `analyze-fixtures.ts` `DNG_CLI_CPP`) at `vendor/dng-cli-cpp`.
3. Same binary as the app's Android path ⇒ identical results by construction.
