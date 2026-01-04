#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: make_checksums.sh <dir>" >&2
  exit 2
fi

DIR="$1"
if [[ ! -d "$DIR" ]]; then
  echo "Not a directory: $DIR" >&2
  exit 1
fi

(
  cd "$DIR"
  sha256sum *.tar.zst *.meta.txt 2>/dev/null | tee SHA256SUMS.txt
)

echo "Wrote: $DIR/SHA256SUMS.txt"
