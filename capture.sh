#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR outside the project for capture evidence}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p bash -n "$PROJECT_DIR/capture.sh"

# The runtime capture helper opens the exact URL, waits for the game canvas and
# fonts, takes desktop/mobile screenshots, and closes the browser it launched.
set +e
CAPTURE_STRICT=1 \
CAPTURE_READY_SELECTOR='canvas#world' \
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e
if (( status != 0 )); then
  exit "$status"
fi

for view in desktop mobile; do
  file="$CAPTURE_DIR/final-$view.png"
  if [[ ! -s "$file" ]]; then
    echo "Capture did not produce a non-empty screenshot: $file" >&2
    exit 1
  fi
done
