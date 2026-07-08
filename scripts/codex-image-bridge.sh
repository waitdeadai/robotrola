#!/usr/bin/env bash
# Puente: Codex CLI image_gen → output/imagegen/ (una imagen por invocación)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p output/imagegen

CODEX=(codex exec
  --enable image_generation
  --dangerously-bypass-approvals-and-sandbox
  -s danger-full-access
  -C "$ROOT"
  -i assets/betterog.png
  -i assets/hero.webp
)

gen_one() {
  local out="$1"
  local prompt="$2"
  local refs="${3:-betterog.png character reference for dark luxury; hero.webp only for cream blueprint}"
  if [[ -f "output/imagegen/$out" ]]; then
    echo "skip existing output/imagegen/$out"
    return 0
  fi
  echo "=== generating $out ==="
  printf '%s\n' "Call image_gen.imagegen once. Reference images: $refs.

Prompt:
$prompt

Save the PNG exactly to output/imagegen/$out (create dir if needed). After saving, run: ls -la output/imagegen/$out" \
    | "${CODEX[@]}"
}

while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" ]] && continue
  out=$(echo "$line" | python3 -c "import sys,json; print(json.load(sys.stdin)['out'])")
  prompt=$(echo "$line" | python3 -c "import sys,json; print(json.load(sys.stdin)['prompt'])")
  refs="betterog.png for EVA Mk.II dark luxury character"
  [[ "$out" == "og-blueprint.png" ]] && refs="hero.webp cream editorial blueprint style; no character portrait"
  gen_one "$out" "$prompt" "$refs"
done < scripts/robotrola-images.jsonl

echo "=== batch complete ==="
ls -la output/imagegen/*.png 2>/dev/null || true