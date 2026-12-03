#!/bin/bash
# Build and assemble a self-contained OpenConnect-GUI folder (and release zip)
# from an MSYS2 UCRT64 environment, using openconnect/GnuTLS installed in
# /ucrt64 (see contrib/build_openconnect_ucrt64.sh and docs/COMPILAR.md).
#
# usage (from an UCRT64 shell):
#   FORK_GITHUB_REPO=owner/name contrib/deploy_ucrt64.sh [build-dir] [dist-dir]
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${1:-$ROOT_DIR/build-ucrt64}"
DIST_DIR="${2:-$ROOT_DIR/release}"

if [ "$MSYSTEM" != "UCRT64" ]; then
    echo "run this from an MSYS2 UCRT64 shell" >&2
    exit 1
fi

cmake -G Ninja -S "$ROOT_DIR" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release \
    -DOC_USE_SYSTEM_DEPS=ON -DFORK_GITHUB_REPO="${FORK_GITHUB_REPO:-}"
cmake --build "$BUILD_DIR" --target qt-solutions-master
cmake --build "$BUILD_DIR" --target openconnect-gui

VERSION="$(grep -m1 -oP '^\s+VERSION \K[0-9.]+' "$ROOT_DIR/CMakeLists.txt")"

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"
cp "$BUILD_DIR/bin/openconnect-gui.exe" "$DIST_DIR/"
cp "$BUILD_DIR/bin/vpnc-script.js" "$DIST_DIR/"
cp "$ROOT_DIR/LICENSE.txt" "$DIST_DIR/"
[ -f "$ROOT_DIR/docs/Tutorial-instalacao.pdf" ] && cp "$ROOT_DIR/docs/Tutorial-instalacao.pdf" "$DIST_DIR/"
unzip -q -j -o "$ROOT_DIR/wintun/wintun-0.14.1.zip" "wintun/bin/amd64/wintun.dll" -d "$DIST_DIR"

# Qt libraries and plugins
windeployqt6 --release --no-translations --no-system-d3d-compiler --no-opengl-sw \
    --skip-plugin-types imageformats,generic,networkinformation,sqldrivers,scxmldatamodel \
    "$DIST_DIR/openconnect-gui.exe" >/dev/null

# every other DLL from the UCRT64 prefix that the program or its plugins load
# (objdump, not ldd: ldd runs the exe, which asks for elevation and fails)
copy_deps() {
    objdump -p "$1" | awk '/DLL Name:/ {print $3}' | while read -r base; do
        if [ ! -f "$DIST_DIR/$base" ] && [ -f "/ucrt64/bin/$base" ]; then
            cp "/ucrt64/bin/$base" "$DIST_DIR/"
            copy_deps "$DIST_DIR/$base"
        fi
    done
}
copy_deps "$DIST_DIR/openconnect-gui.exe"
find "$DIST_DIR" -mindepth 2 -name '*.dll' | while read -r plugin; do copy_deps "$plugin"; done

# no debug information: smaller, and no build paths of the machine that built it
find "$DIST_DIR" \( -name '*.dll' -o -name '*.exe' \) ! -name wintun.dll -exec strip --strip-debug {} +

# licenses of everything that is shipped
LIC_DIR="$DIST_DIR/licenses"
NOTICE="$DIST_DIR/THIRD-PARTY-NOTICES.txt"
mkdir -p "$LIC_DIR"
unzip -q -j -o "$ROOT_DIR/wintun/wintun-0.14.1.zip" "wintun/LICENSE.txt" -d "$LIC_DIR/wintun"
{
    echo "OpenConnect-GUI $VERSION (fork with automatic reconnection) is free software"
    echo "under the GNU General Public License version 2 or later (LICENSE.txt)."
    echo "Source code: https://github.com/${FORK_GITHUB_REPO:-<fork>} and"
    echo "https://gitlab.com/openconnect/openconnect-gui (upstream)."
    echo
    echo "It ships the following third-party components, unmodified unless noted."
    echo "License texts are in the licenses/ folder when the package provides them."
    echo
    echo "libopenconnect-5.dll: OpenConnect 9.12, LGPL-2.1, https://www.infradead.org/openconnect/"
    echo "    built from https://gitlab.com/openconnect/openconnect tag v9.12 with"
    echo "    contrib/patches/openconnect-9.12-mingw-compat.patch (a header include)"
    echo "wintun.dll: Wintun 0.14.1, Prebuilt Binaries License, https://www.wintun.net/"
    echo
    echo "From MSYS2 UCRT64 packages (sources: https://github.com/msys2/MINGW-packages):"
} > "$NOTICE"
cp -r /ucrt64/share/licenses/openconnect "$LIC_DIR/" 2>/dev/null || true
find "$DIST_DIR" -name '*.dll' ! -name libopenconnect-5.dll ! -name wintun.dll | sort | while read -r dll; do
    pkg="$(pacman -Qoq "/ucrt64/bin/$(basename "$dll")" 2>/dev/null || \
           pacman -Qoq "/ucrt64/share/qt6/plugins/$(basename "$(dirname "$dll")")/$(basename "$dll")" 2>/dev/null || true)"
    [ -n "$pkg" ] || { echo "no package for $dll" >&2; exit 1; }
    echo "$pkg"
done | sort -u | while read -r pkg; do
    ver="$(pacman -Q "$pkg" | awk '{print $2}')"
    lic="$(pacman -Qi "$pkg" | sed -n 's/^Licenses *: //p')"
    url="$(pacman -Qi "$pkg" | sed -n 's/^URL *: //p')"
    echo "$pkg $ver: $lic, $url" >> "$NOTICE"
    short="${pkg#mingw-w64-ucrt-x86_64-}"
    [ -d "/ucrt64/share/licenses/$short" ] && cp -r "/ucrt64/share/licenses/$short" "$LIC_DIR/"
done

# release zip with a top-level folder
ZIP_NAME="OpenConnect-GUI-$VERSION-win64.zip"
STAGE="$(mktemp -d)"
cp -r "$DIST_DIR" "$STAGE/OpenConnect-GUI-$VERSION"
rm -f "$ROOT_DIR/$ZIP_NAME"
(cd "$STAGE" && zip -q -r -9 "$ROOT_DIR/$ZIP_NAME" "OpenConnect-GUI-$VERSION")
rm -rf "$STAGE"

echo "assembled $DIST_DIR and $ROOT_DIR/$ZIP_NAME"
