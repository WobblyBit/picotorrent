#!/usr/bin/env bash
# Builds the NSIS installer. Usage: packaging/NSIS/build.sh VERSION SRC_DIR [OUT.exe]
# SRC_DIR holds the release files (PicoTorrent.exe, coredb.sqlite, LICENSE, ...). NSIS lives in SDK_Collection.
set -euo pipefail
VERSION="${1:?version, e.g. 0.26.5}"; SRC="$(cd "${2:?source folder}" && pwd -W)"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${3:-$PWD/picotorrent-$VERSION-x64-setup.exe}"
MAKENSIS="${MAKENSIS:-$HOME/source/SDK_Collection/nsis/makensis.exe}"
MSYS2_ARG_CONV_EXCL='*' "$MAKENSIS" -V2 "-DVERSION=$VERSION" "-DSRC=$SRC" "-DOUT=$(cygpath -w "$OUT")" "$(cygpath -w "$HERE/picotorrent.nsi")"
echo "$OUT"
