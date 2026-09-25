#!/usr/bin/env python3
"""Generates the QR code to the Radicle website (assets/brand/qr_radicle.png).

One module = one pixel (the game scales it with nearest filtering), dark on light
for reliable scanning. Needs `segno` (pure Python, BSD): run it from a venv, e.g.
    python3 -m venv /tmp/qrenv && /tmp/qrenv/bin/pip install segno
    /tmp/qrenv/bin/python tools/gen_qr.py [url]
"""
import os
import sys

import segno

URL = sys.argv[1] if len(sys.argv) > 1 else "https://radicle.it"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "brand", "qr_radicle.png")

qr = segno.make(URL, error="m")
qr.save(OUT, scale=1, border=2, dark="#101420", light="#EEEEEE")
print(f"{URL} -> {OUT} (version {qr.version}, {qr.symbol_size(scale=1, border=2)[0]} px)")
