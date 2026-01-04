# Publishing binaries (GitHub Releases)

Goal: publish artifacts so users can install ROS 2 Jazzy on Debian 13 without recompiling.

## Recommended approach

Use **GitHub Releases** with attached assets:
- `ros2-jazzy-debian13-aarch64.tar.zst`
- `roboclaw-ws-debian13-aarch64.tar.zst`
- `SHA256SUMS.txt`

This keeps the repo simple and avoids maintaining an apt repository.

## How to create the public repo

1) Create a new GitHub repo (example name):
- `roboclaw-ros2-binaries`

2) From this folder, initialize and push:

```bash
cd ~/roboclaw-ros2-binaries

git init

git add .

git commit -m "Initial binaries repo scaffolding"

git branch -M main

git remote add origin git@github.com:<your-user-or-org>/roboclaw-ros2-binaries.git

git push -u origin main
```

## Producing the Pi 5 (aarch64) binaries

On the Pi 5 (Debian 13 aarch64), after ROS 2 Jazzy is built:

```bash
cd ~/roboclaw-ros2-binaries
mkdir -p dist

./scripts/package_ros2_jazzy.sh --ros2-src ~/ros2_jazzy --out dist
./scripts/package_roboclaw_ws.sh --ws ~/ros2_ws --out dist
./scripts/make_checksums.sh dist
```

Then upload the files in `dist/` as release assets.

## Verify artifacts (recommended)

Before publishing, verify you did not accidentally package a symlink-install tree:

```bash
./scripts/verify_artifact.sh dist/ros2-jazzy-debian13-$(uname -m).tar.zst
./scripts/verify_artifact.sh dist/roboclaw-ws-debian13-$(uname -m).tar.zst
```

## Important packaging note (symlinks)

If you built with `colcon build --symlink-install`, the install tree may include symlinks back into build/source dirs.
For redistributable binaries, prefer rebuilding with a normal install:

- For ROS 2 base: omit `--symlink-install`.
- For overlay: omit `--symlink-install`.

(You can keep `--symlink-install` for development, but do a separate “release build” for publishing.)

## Do not commit binaries to git

This repo should stay small. Publish binaries as GitHub Release assets instead.
