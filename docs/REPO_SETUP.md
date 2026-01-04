# One-time repo setup (GitHub)

This repo is meant to be public and to host **GitHub Releases** containing prebuilt artifacts.

## Create the GitHub repo

- Create a GitHub repository (example): `roboclaw-ros2-binaries`
- Make it public if you want the community to use it

## Initialize + push from this machine

```bash
cd ~/roboclaw-ros2-binaries

git init

git add .

git commit -m "Scaffold binary release repo"

git branch -M main

git remote add origin git@github.com:<your-user-or-org>/roboclaw-ros2-binaries.git

git push -u origin main
```

## Releases are the distribution mechanism

You do *not* commit binaries to git.
Instead:
- build on the target machine (e.g., Pi 5)
- generate tarballs + checksums in `dist/`
- upload `dist/*` as assets to a GitHub Release

(See `docs/PUBLISHING.md`.)

## Optional: license

If you want, add a LICENSE file for the repo scripts/docs (MIT or Apache-2.0 are common).
This repo does not grant license rights for ROS 2 itself or any third-party dependencies included in artifacts.
