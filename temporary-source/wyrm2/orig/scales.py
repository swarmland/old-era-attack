"""Bake Veyra's seamless scale relief, pigment and edge masks with NumPy."""
import struct
import zlib
from pathlib import Path

import numpy as np

size = 512
rng = np.random.default_rng(905)
y, x = np.indices((size, size)) / size
u = x * 24 + .42 * np.sin(19 * np.sin(2*np.pi*y) + 4*np.pi*x) * .21 + .52*np.sin(6*np.pi*y)
v = y * 28 + .31 * np.sin(8*np.pi*x + np.cos(12*np.pi*y)) + .09*np.sin(38*np.pi*x)
points = rng.uniform(.09, .91, (28, 24, 3))
near = far = np.full_like(x, 100.)
tone = tilt = np.zeros_like(x)
for i in range(-2, 3):
    for j in range(-2, 3):
        a, b = np.floor(u).astype(int) + i, np.floor(v).astype(int) + j
        dx, dy, pigment = points[b % 28, a % 24].transpose(2, 0, 1)
        du, dv = u - a - dx, v - b - dy
        dist = np.hypot(du, dv)
        tone = np.where(dist < near, pigment, tone)
        tilt = np.where(dist < near, dv, tilt)
        far = np.minimum(far, np.maximum(near, dist))
        near = np.minimum(near, dist)
bevel = 1 - np.exp(-6 * (far-near))
height = bevel * (.8 - .26*near - .23*tilt + .13*tone)
pixels = np.stack([height, tone, bevel], axis=2)
data = (255 * pixels.clip(0, 1)).astype('uint8')

def chunk(tag, payload):
    return struct.pack('>I', len(payload)) + tag + payload + struct.pack('>I', zlib.crc32(tag + payload))

header = struct.pack('>IIBBBBB', size, size, 8, 2, 0, 0, 0)
rows = b''.join(b'\0' + row.tobytes() for row in data)
Path(__file__).with_name('surfaces').joinpath('wyrm_scales.png').write_bytes(
    b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', header) + chunk(b'IDAT', zlib.compress(rows)) + chunk(b'IEND', b''))
