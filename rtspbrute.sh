#!/bin/sh
# Run RTSPbrute in Docker, with ./Files mounted as its working directory.
# Usage: ./rtspbrute.sh -t targets.txt [other rtspbrute options]
# Targets, wordlists and reports all live in ./Files. The image is built on first use.
set -eu

cd "$(dirname "$0")"
IMAGE="${RTSPBRUTE_IMAGE:-rtspbrute}"

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
    echo "Image '$IMAGE' not found, building it..." >&2
    docker build -t "$IMAGE" .
fi

TTY=""
if [ -t 0 ] && [ -t 1 ]; then TTY="-t"; fi

exec docker run --rm -i $TTY -u "$(id -u):$(id -g)" -v "$PWD/Files:/RTSPbrute" "$IMAGE" "$@"
