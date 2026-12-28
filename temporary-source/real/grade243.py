import numpy as np
def smooth(a,b,x):
 t=np.clip((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
def H(x,y):
 r=np.hypot(x,y)/11
 s=np.maximum(0.,1-r*r)
 k=1-.5*(a+b)
 fall=np.where(r<a,r*r/(2*a*k),np.where(r>1-b,1-(1-r)**2/(2*b*k),(r-.5*a)/k))
 ridge=.87*x+.493*y
 c=-.493*x+.87*y
 strata=np.sin(.59*ridge+.17*c)*np.cos(.48*c)
 j=smooth(-4,4,.68*x-.55*y+.48*strata)-.5
 spine=1-smooth(.4,7.4,abs(c+.33*strata))
 rock=3.35*j+2.17*(spine-.48)+.43*strata
 return np.where(r>=1,0,np.clip(5.5*(1-fall)+s*(1-s)*rock*smooth(0,d,s),.8*s*s,5.5))
def report():
 ang=np.arange(36)[:,None]*np.pi/18
 r=11*np.sqrt((np.arange(100)+.5)/100)
 x=r*np.cos(ang);y=r*np.sin(ang)
 h=H(7.26*np.cos(ang),7.26*np.sin(ang))
 g=np.arctan(np.hypot(H(x+.63,y)-H(x-.63,y),H(x,y+.63)-H(x,y-.63))/1.26)
 print(a,b,d, (g>.64).sum(),round(g.max(),3),round(np.ptp(h),2), np.round(g[:,:10].mean(),3),np.round(g[:,:10].max(),3))
a,b,d=.2,.2,.39
report()
for a,b in [(.28,.10),(.32,.09),(.29,.08),(.33,.07),(.34,.06)]:
 for d in [.39,.54,.62]: report()
