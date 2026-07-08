#!/usr/bin/env bash
# Post-procesa PNGs y actualiza referencias en el sitio
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
python3 scripts/postprocess-images.py
echo "Assets listos en assets/"
ls -la assets/hero-dark.webp assets/og-social.png assets/avatar-*.webp assets/og-blueprint.png 2>/dev/null || true