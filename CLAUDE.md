# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Docker wrapper for Woolf's RTSPbrute (https://gitlab.com/woolf/RTSPbrute), a tool that brute-forces RTSP routes and credentials on cameras and takes screenshots. The repo contains no RTSPbrute source. It is only a `Dockerfile` plus a sample targets file. No build system, tests or linting.

## Commands

```bash
# Build the image
docker build -f Dockerfile -t rtspbrute .

# Run a scan with Files/ bind-mounted as the container's working dir (/RTSPbrute)
docker run -u "$(id -u):$(id -g)" -v "$PWD/Files:/RTSPbrute" -it rtspbrute -t targets.txt
```

On Windows/PowerShell the mount is `"${PWD}\Files:/RTSPbrute"` (the README shows both forms).

## How the pieces fit

- **Dockerfile**: starts from `ubuntu:22.04`, installs the build dependencies (Python, the ffmpeg/libav* dev libraries, libjpeg and zlib that the `av`/Pillow wheels need), then runs `pip3 install rtspbrute==1.0.4` from PyPI. `ENTRYPOINT` is `/usr/local/bin/rtspbrute`, so any arguments after the image name in `docker run` go straight to rtspbrute; with no arguments it prints `--help`. `WORKDIR` is `/RTSPbrute`.
- **Don't bump the base image.** rtspbrute 1.0.4 (the last release, 2021) pins `av<9` and `Pillow<9`. `av` 8.x has no wheels, so it compiles against system FFmpeg and only supports FFmpeg 4.x (Ubuntu 22.04 ships 4.4). Ubuntu 24.04+ (FFmpeg 6, Python 3.12, PEP 668) breaks the build.
- apt uses `--no-install-recommends`, so `build-essential` is listed explicitly; the `av` compile needs it.
- **Files/**: the bind-mount target. `targets.txt` is a placeholder (`192.168.1.1`) that users replace with their own targets. RTSPbrute writes a timestamped folder per run under `Files/reports/` (gitignored), containing `result.txt` and an `index.html` screenshot gallery.

## Licensing / attribution

The repo is GPL-3.0. Keep the credit to Woolf and the disclaimer in the README (no RTSPbrute code is redistributed here).
