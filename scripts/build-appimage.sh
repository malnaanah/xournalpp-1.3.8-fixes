#!/bin/bash
# Package the built Debian package as an AppImage.
set -e

ROOT=$(cd "$(dirname "$0")/.." && pwd)
BUILD="$ROOT/build"
APPDIR="$BUILD/appimage/AppDir"
TOOLS="$BUILD/appimage-tools"
VERSION=1.3.8-with-fixes
OUT="xournalpp-$VERSION-x86_64.AppImage"

DEB=$(ls -t "$ROOT"/packages/xournalpp_1.3.8-*.deb 2>/dev/null | grep -v dbgsym | head -n 1 || true)
if [ -z "$DEB" ]; then
    echo "No xournalpp Debian package found in packages/; run scripts/build-deb.sh first." >&2
    exit 1
fi

mkdir -p "$TOOLS"
cd "$TOOLS"
if [ ! -f linuxdeploy-x86_64.AppImage ]; then
    wget -c https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
    chmod +x linuxdeploy-x86_64.AppImage
fi
if [ ! -d squashfs-root ]; then
    ./linuxdeploy-x86_64.AppImage --appimage-extract >/dev/null
fi
if [ ! -f linuxdeploy-plugin-gtk.sh ]; then
    wget -c https://raw.githubusercontent.com/linuxdeploy/linuxdeploy-plugin-gtk/master/linuxdeploy-plugin-gtk.sh
    chmod +x linuxdeploy-plugin-gtk.sh
fi
if [ ! -f linuxdeploy-plugin-gettext.sh ]; then
    wget -c https://raw.githubusercontent.com/linuxdeploy/misc-plugins/master/gettext/linuxdeploy-plugin-gettext.sh
    chmod +x linuxdeploy-plugin-gettext.sh
fi

rm -rf "$BUILD/appimage"
mkdir -p "$APPDIR" "$BUILD/appimage/pc"

# The package contains exactly the files that would be installed on the system.
dpkg-deb -x "$DEB" "$APPDIR"

# Stubs for pkg-config modules that the linuxdeploy GTK plugin queries but whose
# development packages are not needed to compile Xournal++.
cat > "$BUILD/appimage/pc/librsvg-2.0.pc" <<'EOF'
prefix=/usr
libdir=${prefix}/lib/x86_64-linux-gnu
includedir=${prefix}/include/librsvg-2.0

Name: librsvg
Version: 2.52.5
Description: stub for linuxdeploy-plugin-gtk
EOF

cat > "$BUILD/appimage/pc/gobject-introspection-1.0.pc" <<'EOF'
prefix=/usr
typelibdir=${prefix}/lib/x86_64-linux-gnu/girepository-1.0

Name: gobject-introspection
Version: 1.72.0
Description: stub for linuxdeploy-plugin-gtk
EOF

export PKG_CONFIG_PATH="$BUILD/appimage/pc"
export LINUXDEPLOY="$TOOLS/squashfs-root/AppRun"
export PATH="$TOOLS:$PATH"
export VERSION
export OUTPUT="$OUT"
export ARCH=x86_64

cd "$BUILD/appimage"
"$LINUXDEPLOY" --appdir="$APPDIR" \
    --plugin gtk --plugin gettext \
    --output appimage \
    --icon-file="$APPDIR/usr/share/icons/hicolor/scalable/apps/com.github.xournalpp.xournalpp.svg" \
    --desktop-file="$APPDIR/usr/share/applications/com.github.xournalpp.xournalpp.desktop"

mv "$BUILD/appimage/$OUT" "$ROOT/packages/$OUT"
echo "Created packages/$OUT"
