# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Docker wrapper for Woolf's RTSPbrute (https://gitlab.com/woolf/RTSPbrute), a tool that brute-forces RTSP routes and credentials on cameras and takes screenshots. The repo contains no RTSPbrute source: RTSPbrute is installed from PyPI at build time. Nothing is published as a pre-built image, by choice, so the README disclaimer ("No copies of RTSPbrute are included") stays true.

## Commands

```bash
docker build -t rtspbrute .            # build
sh tests/smoke-test.sh [image]         # smoke tests: help text, av/Pillow/rich import, localhost scan writes a report owned by the caller
./rtspbrute.sh -t targets.txt          # run (builds the image on first use; mounts ./Files as the container's /RTSPbrute)

# raw equivalent of the wrapper
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD/Files:/RTSPbrute" -it rtspbrute -t targets.txt
```

On Windows/PowerShell the mount is `"${PWD}\Files:/RTSPbrute"` and there is no `-u` (the README shows both forms). CI (`.github/workflows/build.yml`) builds the image and runs the smoke tests on every push and pull request, x86_64 only.

## How the pieces fit

- **Dockerfile** is two-stage. The `build` stage installs the compilers and FFmpeg dev headers and pip-installs `rtspbrute==1.0.4` into a virtualenv at `/opt/venv`. The runtime stage installs only `python3` and the seven FFmpeg 4.4 shared libraries, then copies the venv across. `ENTRYPOINT` is `rtspbrute` (on `PATH` via the venv), so arguments after the image name go straight to it; with none it prints `--help`. RTSPbrute uses the FFmpeg libraries through `av`, not the `ffmpeg` binary.
- **Don't bump the base image.** rtspbrute 1.0.4 (the last release, 2021) pins `av<9` and `Pillow<9`. `av` 8.x has no wheels, so it compiles against system FFmpeg and only supports FFmpeg 4.x (Ubuntu 22.04 ships 4.4). Ubuntu 24.04+ (FFmpeg 6, Python 3.12) breaks the build. Both stages must stay on the same base so the libraries match.
- **Image size (~550MB)** is mostly Mesa/LLVM pulled in by `libavdevice58 → libgl1`. `av`'s `_core` module links `libavdevice`, so it can't simply be left out.
- **.dockerignore** excludes everything except the `Dockerfile`, so scan reports and screenshots in `Files/` never get sent to the Docker daemon.
- **Files/** is the bind-mount target: `targets.txt` (placeholder `192.168.1.1`) plus any custom wordlists (`-r`, `-c`). RTSPbrute writes `reports/<timestamp>/` (`result.txt`, `index.html`, `pics/`), which is gitignored.

## Conventions

- Keep the README's casual, first-person tone when editing it.
- Line endings are LF (enforced by `.gitattributes`).
- Keep the credit to Woolf and the disclaimer in the README. The repo is GPL-3.0.
