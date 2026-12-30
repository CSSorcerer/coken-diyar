#!/usr/bin/env python3
"""Klasördeki resimleri tek tabakada toplar: python3 tools/gezinti_tabaka.py <klasör> <çıktı.png> [sütun] [genişlik]"""
import pathlib
import sys

from PIL import Image, ImageDraw

files = sorted(pathlib.Path(sys.argv[1]).glob("*.png"))
cols = int(sys.argv[3]) if len(sys.argv) > 3 else 3
wide = int(sys.argv[4]) if len(sys.argv) > 4 else 640
first = Image.open(files[0])
tall = wide * first.height // first.width
sheet = Image.new("RGB", (cols * wide, -(-len(files) // cols) * tall))
for n, path in enumerate(files):
    tile = Image.open(path).convert("RGB").resize((wide, tall), Image.LANCZOS)
    ImageDraw.Draw(tile).text((6, 4), path.stem, fill=(255, 255, 0))
    sheet.paste(tile, (n % cols * wide, n // cols * tall))
sheet.save(sys.argv[2])
