"""Periodic wave slopes and refracted seabed irradiance, generated with NumPy."""
import numpy as np
from bake_range import write_png

SIZE = 1024
METRES = 12.
RAYS = 12


def spectrum():
    rng = np.random.default_rng(3452)
    k = np.fft.fftfreq(SIZE)*SIZE
    x, y = np.meshgrid(k, k)
    r = np.hypot(x,y)
    wind = (.29*x+.957*y)/np.maximum(1,r)
    # Directional wind waves, with a high frequency cut-off to avoid
    # aliasing when reflected into a grazing camera.
    amplitude = np.exp(-.5*((r-18)/7.2)**2)+.085*np.exp(-.5*((r-43)/14)**2)
    amplitude *= (.27+.73*wind**2)/np.maximum(1,r)**1.62
    coefficients = np.fft.fft2(rng.standard_normal(r.shape))*amplitude
    dx,dy = (np.fft.ifft2(coefficients*axis*1j).real for axis in (x,y))
    gain = .067/np.sqrt(np.mean(dx**2+dy**2))
    return (dx*gain).astype('f'), (dy*gain).astype('f')


def rays(x, y, dx, dy, depth):
    # Snell refraction at the air-water boundary. Map the incident sun
    # direction onto a plane at constant depth and remove the planar shift.
    sun = np.array([-.67,.485,.562], dtype='f')
    sun /= np.linalg.norm(sun)
    eta = 1/1.333
    inv = 1/np.sqrt(1+dx*dx+dy*dy)
    mu = (sun[1]-sun[0]*dx-sun[2]*dy)*inv
    k = (eta*mu-np.sqrt(1-eta**2*(1-mu*mu)))*inv
    plane = np.sqrt(1-eta**2*(1-sun[1]**2))
    scale = depth*SIZE/METRES
    tx = x+scale*((-sun[0]*eta-k*dx)/(sun[1]*eta-k)+sun[0]*eta/plane)
    ty = y+scale*((-sun[2]*eta-k*dy)/(sun[1]*eta-k)+sun[2]*eta/plane)
    return tx,ty


def scatter(dx,dy,depth):
    light = np.zeros(SIZE*SIZE)
    y,x = np.indices(dx.shape,dtype='f')
    tx,ty = rays(x,y,dx,dy,depth)
    # Stratified subpixel rays per cell, wrapping both axes across the tile.
    for j in range(RAYS):
        v = (j+.5)/RAYS
        u0 = (tx-x)*(1-v)+np.roll(tx-x,-1,0)*v
        v0 = (ty-y)*(1-v)+np.roll(ty-y,-1,0)*v
        u1,v1 = np.roll(u0,-1,1),np.roll(v0,-1,1)
        for i in range(RAYS):
            u = (i+.5)/RAYS
            px = np.floor(x+u+u0*(1-u)+u1*u).astype('i')%SIZE
            py = np.floor(y+v+v0*(1-u)+v1*u).astype('i')%SIZE
            light += np.bincount((py*SIZE+px).ravel(),minlength=SIZE*SIZE)
    light = light.reshape(dx.shape)/RAYS**2
    assert abs(light.mean()-1)<1e-6
    return np.sqrt(light)*.39


if __name__=='__main__':
    sx, sy = spectrum()
    write_png('swell.png',np.stack([.5+sx*2.7,.5+sy*2.7,
                                    scatter(sx,sy,.64),scatter(sx,sy,1.38)], axis=-1))
