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


def soften(h, step):
    """Round the smallest rock fragments without blunting the main crests."""
    return (4*h + np.roll(h, step, 0) + np.roll(h, -step, 0)
            + np.roll(h, step, 1) + np.roll(h, -step, 1)) * .125


def shelter(h, step):
    """Bake sun visibility and concavity for the local range, including deep gullies."""
    shadow = np.zeros_like(h)
    for i in range(1, 436, 3):
        dz = round(i*.84)
        shifted = np.roll(h, (-dz, i), (0, 1))
        shifted[:, :i] = 0
        shifted[-dz:] = 0
        shadow = np.maximum(shadow, shifted-h-i*step*.72)
    exposure = np.zeros_like(h)
    for i in [3, 8, 17, 39, 90]:
        exposure += np.clip((soften(h, i)-h)/(step*i), 0, .55)
    return (1-smooth(shadow/.68)) * (.98-.32*smooth(exposure/1.3))


def erode(h, step, distance):
    """Wash loose material down the fall line and deposit it at the toe."""
    rainfall = smooth(distance/1.45)
    flux = np.zeros_like(h)
    directions = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)]
    for _ in range(4):
        # Water spreads at divides and converges in channels. Transport
        # on the eight downhill neighbours avoids stair steps on diagonals.
        slope = np.gradient(soften(h, 2), step)
        velocity = np.hypot(*slope)
        weights = []
        total = np.full_like(h, .00001)
        for y, x in directions:
            drop = (h-np.roll(h, (-y,-x), (0,1)))/(step*np.hypot(x,y))
            weight = np.maximum(0, drop).astype('f')**2
            weights.append(weight)
            total += weight
        fractions = [w/total for w in weights]
        flow = rainfall.copy()
        for _ in range(96):
            water = rainfall.copy()
            for w, d in zip(fractions, directions, strict=True):
                water += np.roll(flow*w, d, (0,1))*.973
            flow = water
        flux = np.log1p(flow)
        incision = np.clip(soften(flux, 2)-1.1, 0, 6)*smooth(velocity/2.4)
        h -= .041*incision*rainfall
        h += .018*soften(flux, 4)*(1-smooth(velocity/1.15))*rainfall
        h = soften(h, 1)
    return np.maximum(h, 0), flux


def sky_access(h, step, rays=256):
    """Project surrounding peaks onto the sky hemisphere at each sample.

    Integrate the visible part of each azimuth, weighted toward the zenith.
    Near ridges use pixel steps, distant ones use logarithmic spacing.
    """
    radii = np.unique(np.rint(np.geomspace(1, h.shape[1], 196))).astype(int)
    ambient = np.zeros_like(h)
    for i in range(rays):
        theta = 2*np.pi*(i+.5)/rays
        rise = np.zeros_like(h)
        ray = np.sin(theta), np.cos(theta)
        for r in radii:
            y, x = (round(a*r) for a in ray)
            if abs(y)>=h.shape[0] or abs(x)>=h.shape[1]:
                break
            here = (slice(max(-y,0),h.shape[0]-max(y,0)),
                    slice(max(-x,0),h.shape[1]-max(x,0)))
            there = (slice(max(y,0),h.shape[0]+min(y,0)),
                     slice(max(x,0),h.shape[1]+min(x,0)))
            tilt = (h[there]-h[here]) / float(step*np.hypot(x,y))
            np.maximum(rise[here], tilt, out=rise[here])
        ambient += 1/(1+rise*rise)
        if (i+1)%32==0:
            print('Sky visibility', i+1, '/', rays, flush=True)
    return ambient/rays


def deposits(h, step, flux, direct, folds):
    """Snow drifts, exposed sky, rockfall channels and ferric bedding."""
    sky = sky_access(h, step)
    trap = sum(soften(h, s)-h for s in (4, 12, 28))
    channels = smooth((soften(flux, 2)-1.5)/3.4)
    dz, dx = np.gradient(soften(h, 4), step)
    bench = 1/np.sqrt(1+dz*dz+dx*dx)
    frost = smooth((h-5.7-direct*2.3+1.16*folds)/9.2)
    accumulation = bench+.14*channels+.24*np.clip(trap,-1,1)-.07*direct
    drift = frost*smooth((accumulation+.21*frost-.315)/.34)
    iron = .5+.31*np.sin(h*1.76+folds*.78)+.16*np.sin(.34*h+folds)
    write_png('cirque.png', np.stack([drift, sky, channels, iron], axis=-1))


def cirque():
    # Match the two spurs. The 44 x 22 m footprint is shared with reflected rays.
    step = 44/1024
    z, x = np.mgrid[:512, :1024].astype('f')
    x = (x+.5)*step-22
    z = (z+.5)*step-68
    toe = -56+8*np.maximum(0, 1-abs(abs(x)-15)/5)
    distance = np.minimum(np.minimum(toe-z, z+68), 22-abs(x))
    distance = np.minimum(distance, (x+17)+(z+68)*.36)
    # Vary relief along the escarpment. Diagonal folds split each face
    # into descending ribs instead of extruding noise up a vertical wall.
    depth = -z-56
    folds = ridges(x*.95-depth*.29, z*1.27+x*.22, 4.3, 7)
    u = x+noise(x, z, 4.7)*.83
    v = z+noise(z, x, 3.2)*.55
    h = np.zeros_like(x)
    # Each summit has a distinct aspect, shoulder and fall line. The
    # lower side spurs enclose the den without narrowing its approaches.
    # Truncated elliptical ridges. A long west shoulder leads into a
    # saddle, then a high east face, with steeper cliffs on the lee side.
    crests = [(-15,-56,5.6,3.1,5.4,.31), (-10,-62,12.8,7.3,5.1,-.54),
              (-4,-61,8.4,6.4,4.1,.24), (5,-63,18.6,8.5,5.6,-.52),
              (12,-62,11.4,6.2,4.9,.21), (16,-56,6.9,3.9,6.3,-.37)]
    for px, pz, alt, width, length, lean in crests:
        dx = (u-px+(v-pz)*lean)/width
        dz = (v-pz)/length
        radius = np.hypot(dx, dz)
        relief = alt*(1.-.78*np.maximum(radius-.19,0)**1.36)
        # Smooth the intersection of two alluvial fans at the foot.
        h = np.maximum(h,relief)+.21*np.maximum(1.-abs(relief-h)/.84,0.)**2
    # Inclined beds break into narrow scarps above broader shelves.
    datum = .33*u+.17*v+.14*folds
    bed = (h+datum)*2.15
    bedding = .36*np.arctan(2.1*np.sin(bed))+.072*np.sin(bed*2.03)
    h += bedding + .58*folds + 1.23
    apron = smooth((toe-z)/6.4)
    h *= smooth(distance/3.1)*(.26+.74*apron)
    h += smooth(distance/2.4)*(.18*folds+.09*np.sin(.66*bed))
    # Preserve broad silhouettes when sampled by the coarse mesh.
    for radius in (6,4,3,2):
        h = soften(h, radius)
    h = np.clip(h, 0, 30)
    for _ in range(3):
        h = soften(h, 1)
    # Break the steep lower faces into inclined strata with fractured
    # sills. Vary the spacing across a fold, keeping the crown intact.
    joints = noise(x*.91+.25*z, z-.13*x, 1.06)
    split = noise(x+.25*z, z, .39)
    face = smooth(distance/2.3)*smooth(h/2)*(1-smooth((h-10)/7))
    cut = h + .44*u+.11*v+.31*joints
    step_phase = (cut*.81 + .12*np.sin(cut*2.2)) % 1
    terrace = smooth((step_phase-.47)/.29)-step_phase
    crag = np.maximum(0,abs(joints+.22*split)-.17)
    h += face*(terrace*.78+.73*crag+.17*split)
    h, flux = erode(h, step, distance)
    h[distance<=0] = 0
    # Store octahedral normals. Keeping both horizontal axes at full
    # precision avoids a square-root singularity on near-vertical cliffs.
    dz, dx = np.gradient(soften(h, 2), step)
    norm = 1+abs(dz)+abs(dx)
    direct = shelter(h, step)
    deposits(h, step, flux, direct, folds)
    data = np.stack([h/30, .5-.5*dx/norm, .5-.5*dz/norm, direct], axis=-1)
    write_png('vale_range.png', data)


def foothills(image, angle):
    """Paint three wooded slopes into the same cylindrical projection as the peaks."""
    height, width = image.shape[:2]
    a = angle.ravel()
    rows = np.arange(height, dtype='f')[::-1, None]
    for layer, (level, colour) in enumerate([
            (.128, (.443, .53, .625)), (.083, (.315, .413, .476)),
            (.041, (.173, .283, .307))]):
        # Integer harmonics and circular indexing keep the meridian seamless.
        profile = np.full(width, level, dtype='f')
        for freq in (3, 5, 9, 15, 27, 49, 93, 171):
            phase = rng.uniform(-np.pi, np.pi)
            profile += np.sin(freq*a+phase)*.066/freq**.76
        ridge = np.maximum(.008, profile)*height/.42
        canopy = ridge.copy()
        # Sparse pines at the crest, with clumps of shorter trees below.
        for i in range(0, width, 2):
            tip = (i+rng.integers(-1, 2)) % width
            h = (4+layer*3)*rng.uniform(.3, 1.6)
            spread = int(h*.18)+1
            for dx in range(-spread, spread+1):
                j = (tip+dx) % width
                canopy[j] = max(canopy[j], ridge[tip]+h-abs(dx)*4.2)
        span = int(canopy.max())+2
        v = rows[-span:]
        d = (ridge-v)/height
        # Sample on a cylinder to avoid a join at the wrap.
        u = np.cos(a)*width/(2*np.pi)
        w = np.sin(a)*width/(2*np.pi)
        shadow = noise(u+v*.61, w+v*.8, 52)
        foliage = noise(u+v*.09, w+v*.28, 3.8)
        exposure = np.clip(-np.gradient(ridge)*.28+.28, 0, 1)
        light = .94+.13*exposure+.095*shadow+.074*foliage
        light += .065*rng.standard_normal((span, width), dtype='f')
        rgb = np.array(colour, dtype='f')*light[..., None]
        mist = smooth(d*4.7)*.52
        rgb += (np.array([.69,.745,.79],dtype='f')-rgb)*mist[...,None]
        surface = image[-span:]
        weight = smooth((canopy-v+.74)/1.48)[..., None]
        surface[:,:,:3] += (rgb-surface[:,:,:3])*weight
        surface[:,:,3] += (1-surface[:,:,3])*weight[:,:,0]


def horizon():
    # Project concentric ridges into a seamless cylinder. Each azimuth uses
    # a running elevation maximum, so foreground crests hide the valleys.
    width, height = 6144, 576
    # Share the vertical slope with sky_light.gdshaderinc. Sample the
    # faces in depth so successive rows do not form stripes at low angles.
    global rng
    rng = np.random.default_rng(79284)
    angle = (np.arange(width, dtype='f')+.5)*2*np.pi/width
    radius = np.linspace(88, 249, 672, dtype='f')[:, None]
    x, z = np.cos(angle)*radius, np.sin(angle)*radius
    mass = noise(x, z, 72)
    ribs = ridges(x+.31*z, z, 39, 8)
    h = ribs*.76 + mass*16 + 18
    h += 8*smooth((radius-168)/54)*smooth((mass+.76)/1.4)
    h += .47*np.tanh(1.44*np.sin(h*.54+x*.32+z*.19))
    h *= smooth((radius-89)/96)
    h += 2+noise(x, z, 7)*1.6
    h = np.clip(h, 0, radius*.412)
    # Keep the skyline continuous across the cylindrical wrap.
    h = soften(soften(h, 2), 1)
    rise = np.gradient(h, axis=0)/(radius[1]-radius[0])
    slope = (np.roll(h, -1, 1)-np.roll(h, 1, 1))/(radius*4*np.pi/width)
    nx = -rise*np.cos(angle)+slope*np.sin(angle)
    nz = -rise*np.sin(angle)-slope*np.cos(angle)
    ny = 1/np.sqrt(1+nx*nx+nz*nz)
    sun = np.clip((-.67*nx+.49+.56*nz)*ny, 0, 1)
    ice = smooth((h+ny*9-sun*3-34)/9)*smooth((ny-.23)/.41)
    # Alpine timber line fades with altitude. A warm reflected light
    # picks out ridges against the cooler shaded slopes.
    ridge = np.clip(.5+(h-soften(h, 9))*.41,0.,1.)
    light = .147+sun*.37+ny*.095+ice*(.26+.22*sun)+.084*ridge
    haze = .36+smooth((radius-98)/180)*.34+.25*smooth((18-h)/19)
    color = np.stack([light*.92, light, light*1.06], axis=-1)
    forest = smooth((17-h)/10)*smooth((ny-.21)/.66)
    color *= 1-forest[..., None]*np.array([.34,.19,.31],dtype='f')
    color += (sun*ridge)[..., None]*np.array([.106,.056,.013],dtype='f')
    color = color*(1-haze[..., None])+np.array([.631,.713,.82],dtype='f')*haze[..., None]
    cover = np.maximum.accumulate(h/radius, axis=0)
    image = np.zeros((height, width, 4), dtype='f')
    y = (np.arange(height)[::-1]+.5)*.42/height
    for i in range(width):
        index = np.searchsorted(cover[:, i], y)
        hi = np.minimum(index,len(radius)-1)
        lo = np.maximum(hi-1,0)
        low = h[lo,i]/radius[lo,0]
        high = h[hi,i]/radius[hi,0]
        t = np.clip((y-low)/np.maximum(1e-6,high-low),0,1)[:,None]
        image[:, i, :3] = color[lo,i]*(1-t)+color[hi,i]*t
        image[:, i, 3] = smooth(.5+(cover[-1,i]-y)*height/.42)
    foothills(image, angle)
    write_png('horizon.png', image)


if __name__ == '__main__':
    cirque()
    horizon()
