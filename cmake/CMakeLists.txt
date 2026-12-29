# Builds `colorcore` as a STATIC library from the shared C++ core.
# Used by every consumer that compiles from source:
#   - Android: the app module's CMake adds this as a subdir / imports the .a
#   - iOS:     scripts/build-xcframework.sh drives this per Apple arch
#   - macOS:   scripts/build-android.sh is NOT this; the mac CLI uses
#              macos-cli/build.sh directly (simpler single-binary compile)
#
# No third-party deps — pure C++17 (no OpenCV, no libjpeg).
cmake_minimum_required(VERSION 3.18)
project(colorcore LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(CORE_DIR "${CMAKE_CURRENT_LIST_DIR}/../cpp")

add_library(colorcore STATIC
  "${CORE_DIR}/DngParser.cpp"
  "${CORE_DIR}/DngPipeline.cpp"
  "${CORE_DIR}/MedianCut.cpp"
  "${CORE_DIR}/DngDecoderC.cpp"
)

# Public headers — consumers (`#include "DngDecoderC.h"` etc.) resolve here.
target_include_directories(colorcore PUBLIC "${CORE_DIR}")
target_compile_options(colorcore PRIVATE -O2 -Wall -Wextra)
