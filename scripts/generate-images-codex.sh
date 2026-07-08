#!/usr/bin/env bash
# Bridge: Codex CLI image_gen → Robotrola assets/ (wrapper)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
"$ROOT/scripts/codex-image-bridge.sh"
"$ROOT/scripts/postprocess-images.py"
echo "Run ./scripts/publish-assets.sh after updating HTML if needed."