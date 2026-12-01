#!/bin/sh
# Smoke-test a built RTSPbrute image. Usage: tests/smoke-test.sh [image]  (default: rtspbrute)
set -eu

IMAGE="${1:-rtspbrute}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "== 1. no arguments prints help"
docker run --rm "$IMAGE" | grep -q "usage: rtspbrute"

echo "== 2. av, Pillow and rich import"
docker run --rm --entrypoint python3 "$IMAGE" -c \
    "import av, PIL, rich; print('av', av.__version__, '| Pillow', PIL.__version__)"

echo "== 3. scan 127.0.0.1 writes a report to the mounted folder, owned by the caller"
echo 127.0.0.1 > "$WORK/targets.txt"
docker run --rm -u "$(id -u):$(id -g)" -v "$WORK:/RTSPbrute" "$IMAGE" -t targets.txt >/dev/null
REPORT="$(find "$WORK/reports" -name result.txt)"
test -n "$REPORT" && test -f "$(dirname "$REPORT")/index.html"
test "$(stat -c %u "$REPORT")" = "$(id -u)"

echo "All smoke tests passed."
