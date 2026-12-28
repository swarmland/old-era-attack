import numpy as np,sys
for rev in sys.argv[1:]:
 path='pivot'+rev+'.log'
 lines=open(path).read().split('FPS ')[1:]
 for block in lines:
  fps=int(block.splitlines()[0])
  a=np.array([list(map(float,l.split()[1:])) for l in block.splitlines() if l.startswith('POSE ')])
  assert len(a)==220*fps//60
  for name,x,y in [('turn',60,100),('march',100,148),('halt',148,220)]:
   d=a[x*fps//60:y*fps//60]
   print(rev,fps,name,'max cm/frame %.2f, median %.2f, min centre clearance cm %.2f, heading range %.3f, frames without contact %d'%(max(d[:,3])*100,np.median(d[d[:,5]>0,3])*100,min(d[:,4])*100,np.ptp(d[:,2]),sum(d[:,5]==0)))
