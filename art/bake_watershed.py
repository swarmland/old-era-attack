"""Generate the terrain material field from the playable coasts. Run with NumPy."""
import ast
import re
from pathlib import Path

import numpy as np
from bake_range import noise, smooth, soften, write_png

# Two texels per metre. Sample the pixel centre, including the map's gutter.
SOURCE = (Path(__file__).resolve().parents[1] / "sim" / "archipelago.gd").read_text()
SIZE = np.array([int(v)*2+12 for v in re.search(r"LIMIT=Vector2\((\d+),(\d+)\)", SOURCE).groups()])
COASTS = ast.literal_eval(SOURCE.split("const COASTS=")[1].split("\n]")[0] + "]")
SCALE = 2


def coastline(x, z):
    """Signed distance to shore segments, including reflex corners at river mouths."""
    inside = np.zeros((len(z), len(x)), bool)
    distance = np.full(inside.shape, 18**2, 'f')
    for loop in COASTS:
        points = np.reshape(loop, (-1, 2))
        for (a, b), (c, d) in zip(points, np.roll(points, -1, axis=0), strict=True):
            dx, dz = int(c-a), int(d-b)
            if dz:
                rows = np.where((z > b) != (z > d))[0]
                for j in rows:
                    cut = np.searchsorted(x, a + (z[j]-b)*dx/dz)
                    inside[j, :cut] ^= True
            u = slice(*np.searchsorted(x, [min(a,c)-18, max(a,c)+18]))
            v = slice(*np.searchsorted(z, [min(b,d)-18, max(b,d)+18]))
            rx, rz = x[None,u]-float(a), z[v,None]-float(b)
            t = np.clip((rx*dx+rz*dz)/(dx*dx+dz*dz), 0, 1)
            np.minimum(distance[v,u], (rx-t*dx)**2+(rz-t*dz)**2, out=distance[v,u])
    return np.sqrt(distance)*np.where(inside, np.float32(1), np.float32(-1))


def drainage(surface, rain, land):
    """Accumulate runoff over shallow relief. Wet hollows retain silt after drying."""
    flow = np.zeros_like(surface)
    volume = np.zeros_like(flow)
    # Slope-weighted outflow avoids single-pixel staircases on diagonal slopes.
    directions = [(axis, step) for axis in [0,1] for step in [-1,1]]
    slopes = [np.maximum(surface-np.roll(surface, step, axis), 0)
              for axis, step in directions]
    total = sum(slopes)+.001
    for s in slopes:
        s /= total
    for _ in range(64):
        water = rain + flow
        flow = sum(np.roll(water*s, -step, axis)
                   for s, (axis,step) in zip(slopes, directions, strict=True)) * land * .94
        volume += flow
    return np.log1p(soften(volume/64, 1))


def bake():
    x, z = [(np.arange(n*SCALE, dtype='f')+.5)/SCALE-int(n)/2 for n in SIZE]
    coast = coastline(x,z)
    x,z = np.meshgrid(x,z)
    print("Calculated coast distances", flush=True)
    # Broken ridgelines and sloping foothills approaching the cirque.
    u = .83*x+.56*z + noise(x,z,32)*8
    v = .83*z-.56*x + noise(z,x,28)*7
    land = smooth(coast/6)
    climate = noise(u,v,77)*.55 + noise(v,u,28)*.38
    ridges = 1-abs(noise(u*.68,v,15))
    heath = noise(u*.67,v,7)*.43 + noise(x,z,3.4)*.34 + noise(v,u,1.3)*.23
    h = (2.8 + climate*1.65 + .84*ridges + .48*heath) * (.15+.85*land)
    h += .27*coast + .035*noise(x,z,1)
    h += 3*smooth((58-np.hypot(x,z+56))/48)
    runoff = drainage(h, 1+.41*climate, coast>0)
    damp = .49-.31*climate-.25*heath-.14*ridges+.23*(runoff-.45)
    damp += .15*noise(x,z,4.5)
    # Keep an offshore variation field for submerged rock and sand.
    damp = np.where(coast>0,damp,.4+.45*heath+.24*climate)
    relief = .74*climate + .46*ridges + .29*heath - .08*runoff
    dz, dx = np.gradient(soften(relief,1)*SCALE)
    # R = signed metres, GB = dH/dX and dH/dZ, A = retained moisture.
    field = np.stack([coast/36+.5, dx*1.55+.5, dz*1.55+.5, damp], axis=-1)
    field[coast<=-17.99] = [0,.5,.5,.5]
    write_png('watershed.png',field)
    print("Wrote", field.shape)


if __name__ == '__main__':
    bake()
