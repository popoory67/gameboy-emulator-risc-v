#!/usr/bin/env bash
# Download freely distributable Game Boy test ROMs into roms/ (gitignored) and verify their SHA-256.
# ROMs are never committed to this repository.
#
# Usage: scripts/fetch-test-roms.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$ROOT/roms"
mkdir -p "$DEST"

# Blargg's test ROMs, mirrored at github.com/retrio/gb-test-roms, pinned to one commit.
BLARGG_COMMIT=c240dd7d700e5c0b00a7bbba52b53e4ee67b5f15
BLARGG_BASE="https://raw.githubusercontent.com/retrio/gb-test-roms/$BLARGG_COMMIT"

# name | url | sha256
ROMS=(
  "cpu_instrs.gb|$BLARGG_BASE/cpu_instrs/cpu_instrs.gb|8c5e12f41e0ba5bbca796944f92ffe6de28809198682c4332e38d1b3cf56fcf2"
)

for entry in "${ROMS[@]}"; do
  IFS='|' read -r name url sha <<<"$entry"
  file="$DEST/$name"
  if [ ! -f "$file" ]; then
    echo "Downloading $name"
    curl -fsSL -o "$file.tmp" "$url"
    mv "$file.tmp" "$file"
  fi
  if echo "$sha  $file" | sha256sum -c --quiet -; then
    echo "OK: $name"
  else
    echo "ERROR: checksum mismatch for $name" >&2
    exit 1
  fi
done
