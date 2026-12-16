#!/bin/bash
# Build the Debian package and the AppImage.
set -e

ROOT=$(cd "$(dirname "$0")" && pwd)

bash "$ROOT/build-deb.sh"
bash "$ROOT/build-appimage.sh"
