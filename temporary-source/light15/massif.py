def erode(h, step, distance):
    """Wash loose material down the fall line and deposit it at the toe."""
    rainfall = smooth(distance/1.45)
    flux = np.zeros_like(h)
    directions = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)]
    for sweep in range(4):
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


