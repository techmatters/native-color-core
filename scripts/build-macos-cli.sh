#!/usr/bin/env bash
# Build the mac CLI artifact. Thin wrapper over macos-cli/build.sh so all
# three artifact builders live under scripts/ with a consistent interface.
set -euo pipefail
cd "$(dirname "$0")/.."
bash macos-cli/build.sh
# The publishable artifact is the single binary:
echo "artifact: $(pwd)/macos-cli/build/dng-cli-cpp"
