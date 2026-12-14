"""Bake tileable wear, hammered leather and gilt acanthus inlay for the close camera."""
import numpy as np
from bake_range import smooth, write_png


def grain():
    # Each octave wraps exactly, including the scratches across the seam.
    size = 512
    y, x = np.mgrid[:size, :size].astype('f')/size
    rng = np.random.default_rng(6331)

    def band(w, h):
        grid = rng.standard_normal((h, w)).astype('f')
        i, j = (x*w).astype('i'), (y*h).astype('i')
        a, b = smooth(x*w-i), smooth(y*h-j)
        lo = grid[j, i]*(1-a)+grid[j, (i+1)%w]*a
        hi = grid[(j+1)%h, i]*(1-a)+grid[(j+1)%h, (i+1)%w]*a
        return lo*(1-b)+hi*b

    clouds = .5+.12*band(4, 4)+.07*band(13, 13)+.05*band(38, 38)
    tooth = .5+.11*band(512, 512)+.072*band(109, 109)+.06*band(14, 270)
    wear = np.zeros_like(x)
    for _ in range(380):
        a, b = rng.uniform(0, size, 2)
        angle = rng.normal(0, .47)
        dx, dy = np.cos(angle), np.sin(angle)
        length = int(min(160, rng.exponential(24)+4))
        t = np.arange(length*3)/3
        u, v = a+t*dx, b+t*dy
        intensity = smooth(np.sin(np.pi*t/length))*rng.uniform(.32, .96)
        for i in [0, 1]:
            for j in [0, 1]:
                weight = (1-abs(u%1-i))*(1-abs(v%1-j))
                np.maximum.at(wear, ((v.astype(int)+j)%size, (u.astype(int)+i)%size), intensity*weight)

    # Rounded pebble cells, fine pores and shallow creases in the glove.
    cells = 44
    offsets = rng.uniform(.12, .88, (cells, cells, 2))
    px, py = x*cells+.26*band(39, 39), y*cells+.26*band(39, 39)
    nearest = np.full_like(px, 10.)
    second = nearest.copy()
    for i in [-1, 0, 1]:
        for j in [-1, 0, 1]:
            u, v = np.floor(px).astype(int)+i, np.floor(py).astype(int)+j
            ox, oy = offsets[v%cells, u%cells].transpose(2, 0, 1)
            d = (px-u-ox)**2+(py-v-oy)**2
            second = np.minimum(second, np.maximum(d, nearest))
            nearest = np.minimum(nearest, d)
    hide = .21+.49*smooth((second-nearest)*3.8)+.24*tooth+.04*band(130, 86)
    write_png('chased.png', np.stack([clouds, tooth, wear, hide], axis=-1))


def scroll():
    # Mirrored tapered scrolls. A distance field keeps both the engraved
    # border and the raised gold thread crisp under magnification.
    y, x = np.mgrid[:256, :512].astype('f')
    y = abs((y+.5)/128-1)
    x = (x+.5)/256
    ink = np.full_like(x, 10.)

    def stroke(u, v, width):
        for a, b, r in zip(u, v, np.broadcast_to(width, u.shape), strict=True):
            np.minimum(ink, np.hypot(x-a, y-b)-r, out=ink)

    t = np.linspace(0, 1, 360)
    stroke(2*t, .46+.23*np.cos(t*np.pi*2), .015)
    for sign in [-1, 1]:
        a = 1.93+7.6*t
        r = .315*(1-t)+.023
        stroke(1+sign*(.42+r*np.cos(a)), .51+r*np.sin(a), .006+.019*t)
        for k in range(4):
            stem = .065*k
            stroke(1+sign*(stem+.3*t), .23+.075*k+t*(.49-.12*k)+.09*np.sin(np.pi*t),
                   .006+.03*np.sin(np.pi*t))
        stroke(1+sign*(.12*np.sin(t*np.pi)), .09+t*.73, .013)
    cut = np.minimum(ink, np.abs(y-.934)-.018)
    gilt = smooth(.5-cut*108)
    depth = smooth(.5-cut*26)-.57*smooth(.5-(cut-.017)*32)
    write_png('scroll.png', np.stack([gilt, .48+depth, smooth(.5-(cut-.025)*72), np.ones_like(x)], axis=-1))


if __name__ == '__main__':
    grain()
    scroll()
