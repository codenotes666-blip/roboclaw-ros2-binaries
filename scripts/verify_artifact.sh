#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  verify_artifact.sh <artifact.tar.zst>

Extracts the artifact to a temporary directory and checks for symlinks that
escape the extracted tree.

Why:
- If you built with --symlink-install, your install tree may contain symlinks
  back into your source/build directories.
- Those symlinks will break for anyone who installs from the artifact.

Exit codes:
- 0: looks OK
- 1: suspicious symlinks found
EOF
}

if [[ $# -ne 1 ]]; then
  usage
  exit 2
fi

ART="$1"
if [[ ! -f "$ART" ]]; then
  echo "Not a file: $ART" >&2
  exit 2
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

tar --zstd -xvf "$ART" -C "$TMP" >/dev/null

# Determine top-level directory (e.g., jazzy/ or roboclaw_ws/)
TOP="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
if [[ -z "$TOP" ]]; then
  echo "ERROR: artifact extracted no top-level directory" >&2
  exit 2
fi

BAD=0
while IFS= read -r -d '' link; do
  target="$(readlink "$link")"
  # Only check relative symlinks; absolute symlinks are always suspicious here.
  if [[ "$target" = /* ]]; then
    echo "BAD absolute symlink: $link -> $target" >&2
    BAD=1
    continue
  fi

  resolved="$(python3 - <<PY
import os
link = os.path.abspath("$link")
target = os.path.normpath(os.path.join(os.path.dirname(link), "$target"))
print(os.path.abspath(target))
PY
)"

  top_abs="$(python3 - <<PY
import os
print(os.path.abspath("$TOP"))
PY
)"

  case "$resolved" in
    "$top_abs"/*) ;; # ok
    *)
      echo "BAD escaping symlink: $link -> $target (resolves to $resolved)" >&2
      BAD=1
      ;;
  esac

done < <(find "$TOP" -type l -print0)

if [[ "$BAD" -ne 0 ]]; then
  echo "Artifact verification FAILED: escaping/absolute symlinks detected." >&2
  exit 1
fi

echo "Artifact verification OK: no escaping/absolute symlinks found."
