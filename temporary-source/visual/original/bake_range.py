"""Bake local relief for Veyra's cirque and an azimuthal far landscape using NumPy."""
import struct
import zlib
from pathlib import Path

import numpy as np

rng = np.random.default_rng(1942)


def write_png(name, field):
    def chunk(k, b):
        return struct.pack('>I', len(b)) + k + b + struct.pack('>I', zlib.crc32(k+b))

    pixels = np.clip(field*255+.5, 0, 255).astype('uint8')
    height, width = pixels.shape[:2]
    data = b''.join(b'\0'+r.tobytes() for r in pixels)
    out = Path(__file__).parent / 'surfaces' / name
    header = struct.pack('>2I5B', width, height, 8, 6, 0, 0, 0)
    out.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR', header)+chunk(b'IDAT', zlib.compress(data))+chunk(b'IEND', b''))


def smooth(t):
    t = np.clip(t, 0, 1)
    return t*t*(3-2*t)


def noise(x, z, size):
    x, z = x/size, z/size
    ix, iz = np.floor(x).astype('i'), np.floor(z).astype('i')
    u, v = smooth(x-ix), smooth(z-iz)
    grid = rng.uniform(-1, 1, (1024, 1024)).astype('f')

    def row(i):
        return grid[i % 1024, ix % 1024]*(1-u)+grid[i % 1024, (ix+1) % 1024]*u
    return row(iz)*(1-v)+row(iz+1)*v


def ridges(x, z, size, octaves):
    detail = np.zeros_like(x)
    weight = 1
    u = x+noise(x, z, size)*size*.36
    v = z+noise(z, x, size)*size*.27
    for _ in range(octaves):
        ridge = (1-abs(noise(u, v, size)))**2
        detail += (ridge-.42)*weight*size**.82
        weight = np.clip(.45+ridge, .3, 1.)
        u, v = .78*u-.626*v, .626*u+.78*v
        size *= .5
    return detail


def cirque():
    # Match clamp_map's two spurs. Keep the walkable den free of displacement.
    step = 44/1024
    z, x = np.mgrid[:512, :1024].astype('f')
    x = (x+.5)*step-22
    z = (z+.5)*step-68
    toe = -56+8*np.maximum(0, 1-abs(abs(x)-15)/5)
    distance = np.minimum(np.minimum(toe-z, z+68), 22-abs(x))
    distance = np.minimum(distance, (x+17)+(z+68)*.36)
    folds = ridges(x*.92, z*1.02, 5.1, 7)
    u = x+noise(x, z, 4.7)*1.24
    v = z+noise(z, x, 3.2)*.86
    h = np.zeros_like(x)
    for px, pz, alt in [(-14,-58,12),(-10,-62,18),(-4,-63,14),(2,-61,22),(8,-63,17),(14,-61,14),(16,-55,12),(19,-64,10)]:
        h = np.maximum(h, alt-np.hypot((u-px)*1.32, (v-pz)*2.14))
    h = (h+folds*1.01+1.17)*smooth(distance/5.2)**1.37
    h = np.clip(h, 0, 30)
    shadow = np.zeros_like(h)
    for i in range(1, 380, 3):
        shifted = np.roll(h, (-round(i*.84), i), (0, 1))
        shifted[:, :i] = 0
        shifted[-round(i*.84):] = 0
        shadow = np.maximum(shadow, shifted-h-i*step*.72)
    dz, dx = np.gradient(h, step)
    norm = np.sqrt(1+dz*dz+dx*dx)
    write_png('vale_range.png', np.stack([h/30, .5-.5*dx/norm, .5-.5*dz/norm, 1-smooth(shadow/.9)], axis=-1))


def horizon():
    # Project concentric ridges into a seamless cylinder. Each azimuth uses
    # a running elevation maximum, so foreground crests hide the valleys.
    width, height = 4096, 384
    angle = (np.arange(width, dtype='f')+.5)*2*np.pi/width
    radius = np.linspace(88, 249, 448, dtype='f')[:, None]
    x, z = np.cos(angle)*radius, np.sin(angle)*radius
    h = ridges(x, z, 36, 7)*.92+noise(x, z, 77)*19+15
    h *= smooth((radius-89)/96)
    h += 2+noise(x, z, 7)*1.6
    h = np.maximum(h, 0)
    rise = np.gradient(h, axis=0)/(radius[1]-radius[0])
    slope = (np.roll(h, -1, 1)-np.roll(h, 1, 1))/(radius*4*np.pi/width)
    nx = -rise*np.cos(angle)+slope*np.sin(angle)
    nz = -rise*np.sin(angle)-slope*np.cos(angle)
    ny = 1/np.sqrt(1+nx*nx+nz*nz)
    sun = np.clip((-.67*nx+.49+.56*nz)*ny, 0, 1)
    ice = smooth((h+ny*9-sun*3-22)/7)*smooth((ny-.23)/.41)
    light = .18+sun*.42+ny*.1+ice*(.21+.16*sun)
    haze = .36+smooth((radius-98)/180)*.34+.25*smooth((18-h)/19)
    color = np.stack([light*.92, light, light*1.06], axis=-1)
    color = color*(1-haze[..., None])+np.array([.67,.75,.84])*haze[..., None]
    cover = np.maximum.accumulate(h/radius, axis=0)
    image = np.zeros((height, width, 4), dtype='f')
    y = (np.arange(height)[::-1]+.5)*.42/height
    for i in range(width):
        index = np.searchsorted(cover[:, i], y)
        image[:, i, :3] = color[np.minimum(index, len(radius)-1), i]
        image[:, i, 3] = index < len(radius)
    write_png('horizon.png', image)


if __name__ == '__main__':
    cirque()
    horizon()
