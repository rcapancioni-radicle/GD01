#!/usr/bin/env python3
"""Generates the QR code to Radicle's contact page (assets/brand/qr_radicle.png).

The URL carries UTM parameters, so the visits that come from the game can be told
apart in the site analytics (source=gioco, medium=qr, campaign=gd01). Error level L
(the code is shown on a screen, never damaged): keeps it at version 4 (37 px).

One module = one pixel (the game scales it with nearest filtering), dark on light
for reliable scanning. Needs `segno` (pure Python, BSD): run it from a venv, e.g.
    python3 -m venv /tmp/qrenv && /tmp/qrenv/bin/pip install segno
    /tmp/qrenv/bin/python tools/gen_qr.py [url]
"""
import os
import sys

import segno

CONTACT_URL = "https://radicle.it/contatti/?utm_source=gioco&utm_medium=qr&utm_campaign=gd01"
URL = sys.argv[1] if len(sys.argv) > 1 else CONTACT_URL
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "brand", "qr_radicle.png")

qr = segno.make(URL, error="l", micro=False)
qr.save(OUT, scale=1, border=2, dark="#101420", light="#EEEEEE")
print(f"{URL} -> {OUT} (version {qr.version}, {qr.symbol_size(scale=1, border=2)[0]} px)")
