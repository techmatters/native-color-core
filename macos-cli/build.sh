#!/usr/bin/env bash
# Build the mac-hosted CLI around the C++ color core. Apple-Silicon mac only.
# The CLI decodes DNG ROIs through EXACTLY the same C++ the Android app runs
# on-device (and that the offline analysis shells out to), so offline numbers
# are identical to Android by construction.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
CPP_DIR="../cpp"
clang++ -std=c++17 -O2 -Wall -Wextra \
  -I"${CPP_DIR}" \
  main.cpp \
  "${CPP_DIR}/DngParser.cpp" \
  "${CPP_DIR}/DngPipeline.cpp" \
  "${CPP_DIR}/MedianCut.cpp" \
  "${CPP_DIR}/DngDecoderC.cpp" \
  -o build/dng-cli-cpp
echo "built $(pwd)/build/dng-cli-cpp"
