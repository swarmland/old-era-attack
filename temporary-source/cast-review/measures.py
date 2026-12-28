import numpy as np,json
eyes=dict(king=(91,163,94),archon=(92,163,150),reaver=(88,168,131),wizard=(98,166,55),shooter_elf=(98,178,393-246),king_dwarf=(75,181,364-246),sun_knight=(91,166,486-246),stormbinder=(95,163,299-246),shooter_dwarf=(78,178,611-492),shooter=(90,167,604-492),king_elf=(89,167,623-492),geomancer=(74,181,683-492),stonewarden=(63,191,867-738))
for k,(l,r,y) in eyes.items():
 p=np.fromfile(k+'.bin','f').reshape(-1,13)[:,:3]
 f=np.fromfile(k+'ix.bin','I').reshape(-1,3)
 v=p[f]
 a=v[:,0];b=v[:,1]-a;c=v[:,2]-a
 det=b[:,0]*c[:,1]-b[:,1]*c[:,0]; det[det==0]=1e-12
 def depth(x,y):
  u=x-a[:,0];w=y-a[:,1]
  j=(u*c[:,1]-w*c[:,0])/det; m=(b[:,0]*w-b[:,1]*u)/det
  z=(a[:,2]+j*b[:,2]+m*c[:,2])[(j>=0)&(m>=0)&(j+m<=1)]
  return round(float(z.max()),3) if len(z) else 0
 x=((l+r)*.5-128)*.000875; h=1.81+(222-y)*.000875; d=(r-l)*.0004375
 print(k,*(round(a,5) for a in (x,h,d)),[depth(x+i*d,h) for i in [-1,0,1]],'cheek',depth(x+d,h-d),'range',p[:,2].min(),p[:,2].max())
