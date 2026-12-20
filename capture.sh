#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
CAPTURE_DIR="$(mkdir -p "$CAPTURE_DIR" && cd "$CAPTURE_DIR" && pwd)"

case "$CAPTURE_URL" in
  http://*|https://*) ;;
  *) echo "CAPTURE_URL must be an absolute HTTP(S) URL: $CAPTURE_URL" >&2; exit 1 ;;
esac
case "$CAPTURE_DIR/" in
  "$PROJECT_DIR/"*) echo "Capture evidence must be outside the project: $CAPTURE_DIR" >&2; exit 1 ;;
esac
[[ -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]] || { echo "Missing browser capture runtime: $RUNTIME_DIR/scripts/default-capture.mjs" >&2; exit 1; }

# The runtime owns the browser lifecycle, waits for a visible app heading, and emits
# final-desktop.png/final-mobile.png. Strict mode turns page errors into defects.
export CAPTURE_URL CAPTURE_DIR
export CAPTURE_READY_SELECTOR='main h1'
export CAPTURE_STRICT=1
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"

for image in final-desktop.png final-mobile.png; do
  [[ -s "$CAPTURE_DIR/$image" ]] || { echo "Capture did not produce $CAPTURE_DIR/$image" >&2; exit 1; }
  /usr/bin/time -p file "$CAPTURE_DIR/$image"
done
