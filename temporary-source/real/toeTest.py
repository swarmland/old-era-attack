import numpy as np
def ramp(a,b,t):
 t=np.clip((t-a)/(b-a),0,1)
 return t*t*(3-2*t)
def h(x,y,k):
 r=np.hypot(x,y)/11
 u=.87*x+.493*y
 v=-.493*x+.87*y
 s=np.sin(.59*u+.17*v)*np.cos(.48*v)
 j=ramp(-4,4,.68*x-.55*y+.48*s)-.5
 w=1-ramp(.4,7.4,abs(v+.33*s))
 rock=3.35*j+2.17*(w-.48)+.43*s
 warp=.5+.24*np.sin(1.14*u+.27*v)+.26*np.sin(.97*v+.24*u)
 q=np.minimum(1.,r+k*ramp(.44,.94,r)*warp**3*np.clip(.65-.42*rock,.0,1.))
 f=np.where(q<.3,q*q/.492,np.where(q>.94,1-(1-q)**2/.0984,(q-.15)/.82))
 return np.where(r<1,np.clip((5.5+1.476*r*r*rock)*(1-f),.8*(1-r*r)**2,5.5),0.)
a=np.arange(36)[:,None]*np.pi/18
r=np.sqrt((np.arange(100)+.5)*.01)*11
x,y=np.cos(a)*r,np.sin(a)*r
for k in [0,.03,.05,.07,.09,.11,.14]:
 dx=h(x+.63,y,k)-h(x-.63,y,k)
 dy=h(x,y+.63,k)-h(x,y-.63,k)
 slope=np.arctan(np.hypot(dx,dy)/1.26)
 print(k,np.sum(slope>.64),slope.max(),np.ptp(h(7.26*np.cos(a),7.26*np.sin(a),k)))
