"""Build the linear displacement, slope and solar visibility field for the Vale.
Run with Python and NumPy. R = height, GB = gradient normal XZ, A = visibility.
"""
import struct
import zlib
from pathlib import Path

import numpy as np

rng = np.random.default_rng(1942)
W,H = 1152,960
z,x = np.mgrid[:H,:W].astype('f')
x=(x+.5-W/2)*.4
z=(z+.5-H/2)*.4

def smooth(t):
    t=np.clip(t,0,1)
    return t*t*(3-2*t)

def noise(x,z,size):
    x=x/size+500
    z=z/size+500
    ix=np.floor(x).astype('i')
    iz=np.floor(z).astype('i')
    u,v=smooth(x-ix),smooth(z-iz)
    grid=rng.uniform(-1,1,(1024,1024)).astype('f')
    def row(i):
        return grid[i%1024,ix%1024]*(1-u)+grid[i%1024,(ix+1)%1024]*u
    return row(iz)*(1-v)+row(iz+1)*v

# Warp the drainage lines and fracture the rock in successively smaller bands.
u=x+noise(x,z,25)*8+noise(x,z,6)*1.4
v=z+noise(z,x,19)*7+noise(z,x,7)*1.7
warp_x,warp_z=u,v
detail=np.zeros_like(x)
weight=1
for size in [23,11,5.4,2.7,1.3,.67]:
    ridge=(1-abs(noise(u,v,size)))**2
    detail+=(ridge-.42)*weight*size**.79
    weight=np.clip(.46+ridge,.3,1.)
    u,v=.78*u-.626*v,.626*u+.78*v

# Two overlapping chains with isolated horns, not a circular rim.
edge=np.maximum(abs(x)-106,abs(z)-61)
h=np.zeros_like(x)
for i in range(76):
    theta=i*2.4
    dx,dz=np.cos(theta),np.sin(theta)
    dist=1/max(abs(dx)/107,abs(dz)/62)+rng.uniform(44,105)
    peak=rng.uniform(28,74)
    h=np.maximum(h,peak-np.hypot(u-dx*dist,v-dz*dist)*rng.uniform(.85,1.58))
h=(h+detail*1.21+4)*smooth((edge-12)/54)
# The dragon cirque rises behind the playable northern boundary.
den=np.zeros_like(x)
for px,pz,alt,slope in [(-22,-69,24,1.6),(-9,-81,42,1.68),(3,-73,35,1.86),(15,-84,51,1.8),(24,-66,25,1.65)]:
    den=np.maximum(den,alt-np.hypot(x+.28*(warp_x-x)-px,z+.32*(warp_z-z)-pz)*slope)
toe=-z-60+smooth((22-abs(x))/8)*(3.4-4.4*abs(np.sin(x*.106))**2)
den=(den+detail*1.21+4)*smooth((toe+np.clip(detail*.17,-1.,.5))/(10.+3.*np.sin(x*.39)))*smooth((43-abs(x))/14)
h=np.maximum(h,den)
h=np.clip(h*smooth((182-abs(z))/16)*smooth((224-abs(x))/14),0,113)
# Track uphill occlusion along the sun's azimuth.
shadow=np.zeros_like(h)
for i in range(1,100):
    shadow=np.maximum(shadow,np.roll(h,(-round(i*.84),i),(0,1))-h-i*.4*.72)
dz,dx=np.gradient(h,.4)
norm=np.sqrt(1+dz*dz+dx*dx)
field=np.stack([h/114,.5-.5*dx/norm,.5-.5*dz/norm,1-smooth(shadow/3.5)],axis=-1)
def chunk(k,b):
    return struct.pack('>I',len(b))+k+b+struct.pack('>I',zlib.crc32(k+b))
data=b''.join(b'\0'+r.tobytes() for r in (field*255+.5).astype('uint8'))
out=Path(__file__).parent/'surfaces'/'vale_range.png'
out.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',W,H,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
