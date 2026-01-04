#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  package_roboclaw_ws.sh --ws <path-to-ros2_ws> --out <out-dir>

Packages a colcon overlay workspace install tree into a compressed tarball
suitable for publishing as a GitHub Release asset.

Requirements:
- The overlay build must already be complete.
- Expects: <ws>/install/setup.bash

IMPORTANT:
- For distribution, prefer building the overlay WITHOUT --symlink-install,
  otherwise the install tree may contain symlinks back into your source/build dirs.

Example:
  ./scripts/package_roboclaw_ws.sh --ws ~/ros2_ws --out dist
EOF
}

WS=""
OUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ws)
      WS="$2"; shift 2;;
    --out)
      OUT_DIR="$2"; shift 2;;
    -h|--help)
      usage; exit 0;;
    *)
      echo "Unknown arg: $1" >&2
      usage
      exit 2
      ;;
  esac
done

if [[ -z "$WS" || -z "$OUT_DIR" ]]; then
  usage
  exit 2
fi

INSTALL_DIR="$WS/install"
if [[ ! -f "$INSTALL_DIR/setup.bash" ]]; then
  echo "ERROR: expected overlay install at: $INSTALL_DIR/setup.bash" >&2
  echo "Build the overlay first (colcon build) before packaging." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

OS_ID="debian"
OS_VER="13"
ARCH="$(uname -m)"
DATE="$(date -u +%Y%m%dT%H%M%SZ)"

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

mkdir -p "$STAGE_DIR/roboclaw_ws"
cp -a "$INSTALL_DIR" "$STAGE_DIR/roboclaw_ws/"

TARBALL="$OUT_DIR/roboclaw-ws-${OS_ID}${OS_VER}-${ARCH}.tar.zst"
(
  cd "$STAGE_DIR" && \
  tar --zstd -cvf "$PWD/$TARBALL" roboclaw_ws
)

{
  echo "created_utc=$DATE"
  echo "os=${OS_ID}${OS_VER}"
  echo "arch=$ARCH"
  echo "workspace_dir=$WS"
} > "$OUT_DIR/roboclaw-ws-${OS_ID}${OS_VER}-${ARCH}.meta.txt"

echo "Wrote: $TARBALL"
