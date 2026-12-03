#!/bin/bash
# Build libopenconnect for the native MSYS2 UCRT64 build of OpenConnect-GUI and
# install it into /ucrt64 (see docs/COMPILAR.md).
#
# usage (from an UCRT64 shell):  contrib/build_openconnect_ucrt64.sh [work-dir]
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${1:-$ROOT_DIR/build-openconnect}"
OC_TAG=v9.12

if [ "$MSYSTEM" != "UCRT64" ]; then
    echo "run this from an MSYS2 UCRT64 shell" >&2
    exit 1
fi

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"
[ -d openconnect ] || git clone -q -b "$OC_TAG" --depth 1 https://gitlab.com/openconnect/openconnect.git
cd openconnect
git checkout -q -- .
# newer mingw-w64 no longer ships sec_api/stdlib_s.h
git apply --ignore-whitespace "$ROOT_DIR/contrib/patches/openconnect-9.12-mingw-compat.patch"

./autogen.sh
mkdir -p build && cd build
# --disable-nls: the GUI is in English and decodes log messages as UTF-8;
# translated messages would come in the ANSI code page and show broken accents
CFLAGS="-O2 -Wno-error=incompatible-pointer-types" ../configure --prefix=/ucrt64 \
    --disable-dependency-tracking --disable-nls --with-gnutls --without-openssl \
    --without-libpskc --without-libproxy --with-vpnc-script=vpnc-script-win.js
make clean
make -j"$(nproc)"
make install

mkdir -p /ucrt64/share/licenses/openconnect
cp ../COPYING.LGPL /ucrt64/share/licenses/openconnect/
echo "libopenconnect $OC_TAG installed in /ucrt64"
