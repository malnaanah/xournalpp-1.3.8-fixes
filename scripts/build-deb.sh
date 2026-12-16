#!/bin/bash
# Build the Debian package from a pristine v1.3.8 tree plus the local patches.
# Requirements (Ubuntu 22.04): debhelper, cmake, help2man, git and the
# Build-Depends listed in sources/xournalpp-1.3.8/debian/control.
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="$ROOT/build"
SRC="$BUILD/src"
VERSION=1.3.8-4
PATCH_DIR="$ROOT/patches"

rm -rf "$SRC"
mkdir -p "$SRC" "$ROOT/packages"
tar -C "$ROOT/sources/xournalpp-1.3.8" --exclude=.git -cf - . | tar -C "$SRC" -xf -

for p in "$PATCH_DIR"/*.patch; do
    echo "Applying $(basename "$p")"
    patch -d "$SRC" -p1 --batch --forward < "$p"
done

# Package version entry (build metadata only, not part of the patches)
{
    echo "xournalpp ($VERSION) unstable; urgency=medium"
    echo
    echo "  * Add \"(with fixes)\" to the version shown in the About dialog"
    echo "  * Keep the insert-page popover within the screen"
    echo "  * Leave fullscreen mode with Escape"
    echo
    echo " -- Mahmoud Alnaanah <malnaanah@users.noreply.github.com>  $(date -R)"
    echo
    cat "$SRC/debian/changelog"
} > "$SRC/debian/changelog.new"
mv "$SRC/debian/changelog.new" "$SRC/debian/changelog"

cd "$SRC"
dpkg-buildpackage -b -us -uc -d -j"$(nproc)"

mv "$BUILD/xournalpp_${VERSION}_amd64.deb" "$ROOT/packages/"
rm -f "$BUILD"/*.ddeb "$BUILD"/*.buildinfo "$BUILD"/*.changes

echo "Created packages/xournalpp_${VERSION}_amd64.deb"
