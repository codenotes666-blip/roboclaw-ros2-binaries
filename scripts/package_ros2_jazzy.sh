#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  package_ros2_jazzy.sh --ros2-src <path-to-ros2_jazzy> --out <out-dir>

Packages a ROS 2 Jazzy source-build install tree into a compressed tarball
suitable for publishing as a GitHub Release asset.

Requirements:
- The ROS 2 build must already be complete.
- Expects: <ros2-src>/install/setup.bash

Example:
  ./scripts/package_ros2_jazzy.sh --ros2-src ~/ros2_jazzy --out dist
EOF
}

ROS2_SRC=""
OUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ros2-src)
      ROS2_SRC="$2"; shift 2;;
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

if [[ -z "$ROS2_SRC" || -z "$OUT_DIR" ]]; then
  usage
  exit 2
fi

INSTALL_DIR="$ROS2_SRC/install"
if [[ ! -f "$INSTALL_DIR/setup.bash" ]]; then
  echo "ERROR: expected ROS 2 install at: $INSTALL_DIR/setup.bash" >&2
  echo "Build ROS 2 first (colcon build) before packaging." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

OS_ID="debian"
OS_VER="13"
ARCH="$(uname -m)"
DATE="$(date -u +%Y%m%dT%H%M%SZ)"

# We package into a directory named 'jazzy' so it can be extracted under /opt/ros.
STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

mkdir -p "$STAGE_DIR/jazzy"

# Copy install tree as-is.
# NOTE: if you built with --symlink-install, this will preserve symlinks;
# for distribution, prefer a non-symlink install.
cp -a "$INSTALL_DIR" "$STAGE_DIR/jazzy/"

TARBALL="$OUT_DIR/ros2-jazzy-${OS_ID}${OS_VER}-${ARCH}.tar.zst"

# Create tarball.
(
  cd "$STAGE_DIR" && \
  tar --zstd -cvf "$PWD/$TARBALL" jazzy
)

# Metadata
{
  echo "created_utc=$DATE"
  echo "os=${OS_ID}${OS_VER}"
  echo "arch=$ARCH"
  echo "source_dir=$ROS2_SRC"
} > "$OUT_DIR/ros2-jazzy-${OS_ID}${OS_VER}-${ARCH}.meta.txt"

echo "Wrote: $TARBALL"
