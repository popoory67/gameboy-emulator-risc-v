#!/usr/bin/env bash
set -euo pipefail

CONF="${1:-debug}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SAMEBOY="$ROOT/third_party/SameBoy"
OUT="$ROOT/build/rv64-$CONF"
BOOTROMS="$ROOT/build/native-debug/bin/BootROMs"
CROSS=riscv64-linux-gnu

if [ ! -d "$BOOTROMS" ]; then
    echo "ERROR: $BOOTROMS not found. Run scripts/build-native.sh first." >&2
    exit 1
fi

make -C "$SAMEBOY" -j"$(nproc)" tester \
    CONF="$CONF" \
    CC="$CROSS-gcc -march=rv64gc -mabi=lp64d" \
    NATIVE_CC=gcc \
    STRIP="$CROSS-strip" \
    BIN="$OUT/bin" \
    OBJ="$OUT/obj" \
    PB12_COMPRESS="$OUT/pb12" \
    BOOTROMS_DIR="$BOOTROMS"

TESTER="$OUT/bin/tester/sameboy_tester"
echo
echo "Built: $TESTER"
file "$TESTER"

if [ -n "$(git -C "$SAMEBOY" status --porcelain)" ]; then
    echo "ERROR: build modified third_party/SameBoy:" >&2
    git -C "$SAMEBOY" status --porcelain >&2
    exit 1
fi
echo "OK: third_party/SameBoy unchanged"
