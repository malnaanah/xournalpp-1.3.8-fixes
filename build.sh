#!/bin/bash
# Build the Debian package and the AppImage.
set -e

ROOT=$(cd "$(dirname "$0")" && pwd)

bash "$ROOT/scripts/build-deb.sh"
bash "$ROOT/scripts/build-appimage.sh"
