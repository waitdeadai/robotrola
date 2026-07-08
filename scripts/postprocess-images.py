#!/usr/bin/env python3
"""Convierte PNGs de output/imagegen/ → assets/ optimizados."""
from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "output" / "imagegen"
DST = ROOT / "assets"


def save_webp(src: Path, dst: Path, width: int, quality: int = 82) -> None:
    img = Image.open(src).convert("RGB")
    if img.width > width:
        h = int(img.height * width / img.width)
        img = img.resize((width, h), Image.Resampling.LANCZOS)
    dst.parent.mkdir(parents=True, exist_ok=True)
    img.save(dst, "WEBP", quality=quality, method=6)
    print(f"webp {dst.relative_to(ROOT)} ({dst.stat().st_size // 1024}KB)")


def save_og(src: Path, dst: Path, size: tuple[int, int] = (1200, 630)) -> None:
    img = Image.open(src).convert("RGB")
    tw, th = size
    scale = max(tw / img.width, th / img.height)
    nw, nh = int(img.width * scale), int(img.height * scale)
    img = img.resize((nw, nh), Image.Resampling.LANCZOS)
    left = (nw - tw) // 2
    top = (nh - th) // 2
    img = img.crop((left, top, left + tw, top + th))
    dst.parent.mkdir(parents=True, exist_ok=True)
    img.save(dst, "PNG", optimize=True)
    print(f"og {dst.relative_to(ROOT)} ({dst.stat().st_size // 1024}KB)")


def main() -> None:
    mapping = [
        ("hero-dark.png", lambda s: save_webp(s, DST / "hero-dark.webp", 1200)),
        ("og-social.png", lambda s: save_og(s, DST / "og-social.png")),
        ("avatar-eva.png", lambda s: save_webp(s, DST / "avatar-eva.webp", 600)),
        ("avatar-02.png", lambda s: save_webp(s, DST / "avatar-02.webp", 600)),
        ("avatar-03.png", lambda s: save_webp(s, DST / "avatar-03.webp", 600)),
        ("avatar-custom.png", lambda s: save_webp(s, DST / "avatar-custom.webp", 600)),
        ("og-blueprint.png", lambda s: save_og(s, DST / "og-blueprint.png")),
    ]
    for name, fn in mapping:
        src = SRC / name
        if not src.exists():
            print(f"missing {src.relative_to(ROOT)} — skip")
            continue
        fn(src)
    print("done")


if __name__ == "__main__":
    main()