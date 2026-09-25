#!/usr/bin/env python3
"""Renders hand-authored pixel art from text files to PNG (via ImageMagick).

Format (.px):
    palette:           # one line per color: <char> <#RRGGBB or #RRGGBBAA>
      K #0A0C12
      ...
    frame <name>:      # rows of equal width; '.' is transparent
      ....KKKK....
Rows can also be written as spans: "@<x> <chars>" fills from column x (rest '.').
Usage: tools/pixelart/render.py file.px out.png [--width W --height H]
Frames are appended horizontally, in file order.
"""
import os
import subprocess
import sys
import tempfile


def parse(path):
    palette, frames, current, width = {}, [], None, None
    mode = None
    for raw in open(path):
        line = raw.rstrip("\n")
        if not line.strip() or line.strip().startswith("#"):
            continue
        if line.startswith("palette:"):
            mode = "palette"; continue
        if line.startswith("frame "):
            mode = "frame"; current = []; frames.append((line[6:].rstrip(":").strip(), current)); continue
        if line.startswith("width:"):
            width = int(line.split(":")[1]); continue
        body = line.strip()
        if mode == "palette":
            ch, color = body.split()[:2]
            palette[ch] = color
        elif mode == "frame":
            if body.startswith("@"):
                x, chars = body[1:].split(" ", 1)
                row = "." * int(x) + chars
                current.append(row)
            else:
                current.append(body)
    return palette, frames, width


def hex_rgba(color):
    c = color.lstrip("#")
    if len(c) == 6:
        c += "FF"
    return tuple(int(c[i:i + 2], 16) for i in range(0, 8, 2))


def render(path, out):
    palette, frames, width = parse(path)
    w = width or max(len(r) for _, rows in frames for r in rows)
    h = max(len(rows) for _, rows in frames)
    pixels = bytearray()
    total_w = w * len(frames)
    for y in range(h):
        for _, rows in frames:
            row = rows[y] if y < len(rows) else ""
            row = row.ljust(w, ".")[:w]
            for ch in row:
                pixels += bytes(hex_rgba(palette[ch]) if ch in palette else (0, 0, 0, 0))
    with tempfile.NamedTemporaryFile(suffix=".pam", delete=False) as f:
        f.write(f"P7\nWIDTH {total_w}\nHEIGHT {h}\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n".encode())
        f.write(pixels)
        tmp = f.name
    subprocess.run(["magick", tmp, "-strip", "-define", "png:exclude-chunk=date,time", "PNG32:" + out], check=True)
    os.unlink(tmp)
    unknown = {ch for _, rows in frames for r in rows for ch in r if ch != "." and ch not in palette}
    if unknown:
        print("warning: unknown palette chars", unknown, file=sys.stderr)


if __name__ == "__main__":
    render(sys.argv[1], sys.argv[2])
