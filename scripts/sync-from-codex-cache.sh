#!/usr/bin/env bash
# Copia los PNG más recientes del cache de Codex si aún no existen en output/imagegen/
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="${CODEX_HOME:-$HOME/.codex}/generated_images"
OUT="$ROOT/output/imagegen"
mkdir -p "$OUT"

mapfile -t RECENT < <(find "$CACHE" -type f -name '*.png' -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -20 | cut -d' ' -f2-)
python3 - "$OUT" "${RECENT[@]}" <<'PY'
import shutil, sys
from pathlib import Path
from PIL import Image

out = Path(sys.argv[1])
files = [Path(p) for p in sys.argv[2:]]
portraits = [p for p in files if Image.open(p).size[1] > Image.open(p).size[0]]
landscapes = [p for p in files if Image.open(p).size[0] >= Image.open(p).size[1]]

targets = {
    'avatar-03.png': portraits[-3] if len(portraits) >= 3 else None,
    'avatar-custom.png': portraits[-2] if len(portraits) >= 2 else None,
    'og-blueprint.png': landscapes[-1] if landscapes else None,
}
for name, src in targets.items():
    dst = out / name
    if dst.exists() or not src or not src.exists():
        continue
    shutil.copy2(src, dst)
    print(f'copied {src.name} -> {dst}')
PY
ls -la "$OUT"/*.png 2>/dev/null || true