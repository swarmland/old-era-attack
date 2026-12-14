"""Bake Veyra's seamless scale relief, pigment and edge masks with NumPy."""
import struct
import zlib
from pathlib import Path

import numpy as np

size = 1024
rng = np.random.default_rng(905)
y, x = np.indices((size, size)) / size
# A staggered lattice makes longitudinal bands of irregular, overlapping
# scales. Both the row parity and the domain warp repeat across the tile.
u = x * 24 + .21*np.sin(6*np.pi*y + 2*np.sin(4*np.pi*x)) + .037*np.sin(34*np.pi*y)
v = y * 28 + .24*np.sin(8*np.pi*x + np.cos(12*np.pi*y)) + .05*np.sin(38*np.pi*x)
points = rng.uniform(.27, .73, (28, 24, 2))
pigment = rng.uniform(.04, .96, (28, 24))
near = far = np.full_like(x, 100.)
tone = tip = lateral = np.zeros_like(x)
for j in range(-1, 2):
    b = np.floor(v).astype(int) + j
    offset = .5 * (b % 2)
    for i in range(-1, 2):
        a = np.floor(u-offset).astype(int) + i
        dx, dy = points[b % 28, a % 24].transpose(2, 0, 1)
        du, dv = u-offset-a-dx, v-b-dy
        dist = np.hypot(du*(1.04-.24*dv), dv*.93)
        inside = dist < near
        tone = np.where(inside, pigment[b % 28, a % 24], tone)
        tip = np.where(inside, dv, tip)
        lateral = np.where(inside, du, lateral)
        far = np.minimum(far, np.maximum(near, dist))
        near = np.minimum(near, dist)
bevel = 1 - np.exp(-12 * (far-near))
keel = np.exp(-32 * (lateral+.067*tip)**2)
pores = rng.normal(0, .018, x.shape)
height = bevel * (.56 - .19*near - .26*tip + .17*tone + .136*keel + pores)
pixels = np.stack([height, tone, bevel], axis=2)
data = (255 * pixels.clip(0, 1)).astype('uint8')

def chunk(tag, payload):
    return struct.pack('>I', len(payload)) + tag + payload + struct.pack('>I', zlib.crc32(tag + payload))

header = struct.pack('>IIBBBBB', size, size, 8, 2, 0, 0, 0)
rows = b''.join(b'\0' + row.tobytes() for row in data)
Path(__file__).with_name('surfaces').joinpath('wyrm_scales.png').write_bytes(
    b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', header) + chunk(b'IDAT', zlib.compress(rows)) + chunk(b'IEND', b''))
