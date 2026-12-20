#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"

[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }
[[ -f "$PROJECT_DIR/app/index.html" ]] || { echo "Missing static entry point: $PROJECT_DIR/app/index.html" >&2; exit 1; }

# This project is dependency-free static HTML/CSS/JS; copying its app directory is the build.
/usr/bin/time -p mkdir -p "$BUILD_DIR"
/usr/bin/time -p cp -R "$PROJECT_DIR/app/." "$BUILD_DIR/"
[[ -s "$BUILD_DIR/index.html" ]] || { echo "Build did not produce $BUILD_DIR/index.html" >&2; exit 1; }

# The controller reads this deployment manifest to find the built static directory.
WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
/usr/bin/time -p mkdir -p "$WEB_DIR"
/usr/bin/time -p env PROJECT_DIR="$PROJECT_DIR" BUILD_DIR="$BUILD_DIR" WEB_DIR="$WEB_DIR" node --input-type=module -e 'import { writeFileSync } from "node:fs"; writeFileSync(`${process.env.WEB_DIR}/deployment-output.json`, JSON.stringify({ project: process.env.PROJECT_DIR, directory: process.env.BUILD_DIR }) + "\n");'

cd "$BUILD_DIR"
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$BUILD_DIR"
