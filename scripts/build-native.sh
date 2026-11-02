#!/usr/bin/env bash
# Build SameBoy's headless tester and its open-source boot ROMs for the HOST (x86-64 Linux).
#
# Usage: scripts/build-native.sh [debug|release]      (default: debug)
#
# Everything is written to build/native-<conf>/; third_party/SameBoy is never modified.
set -euo pipefail

CONF="${1:-debug}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SAMEBOY="$ROOT/third_party/SameBoy"
OUT="$ROOT/build/native-$CONF"

# Notes on the make variables (see SameBoy's Makefile):
#   CC            compiler for the emulator itself (the TARGET compiler; here target == host).
#                 Set explicitly: the Makefile silently switches to clang if it is installed.
#   NATIVE_CC     compiler for pb12, a helper tool that runs DURING the build (always the host).
#   CONF          debug = -g, no -O (i.e. -O0);  release = -O3 -ffast-math -flto
#   BIN, OBJ      output dirs (default build/ inside the SameBoy tree -> moved out-of-tree)
#   PB12_COMPRESS path of the pb12 helper binary (also defaults to inside the SameBoy tree)
# Do NOT pass CFLAGS= on the command line: it would replace every `CFLAGS +=` in the Makefile.
make -C "$SAMEBOY" -j"$(nproc)" tester \
    CONF="$CONF" \
    CC=gcc \
    NATIVE_CC=gcc \
    BIN="$OUT/bin" \
    OBJ="$OUT/obj" \
    PB12_COMPRESS="$OUT/pb12"

echo
echo "Built: $OUT/bin/tester/sameboy_tester"
ls -1 "$OUT/bin/tester/"

# Out-of-tree check: the upstream submodule must still be pristine.
if [ -n "$(git -C "$SAMEBOY" status --porcelain)" ]; then
    echo "ERROR: build modified third_party/SameBoy:" >&2
    git -C "$SAMEBOY" status --porcelain >&2
    exit 1
fi
echo "OK: third_party/SameBoy unchanged"
