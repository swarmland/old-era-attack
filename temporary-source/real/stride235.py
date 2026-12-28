import numpy as np,sys
for rev in sys.argv[1:]:
 a=np.array([list(map(float,line.split()[1:])) for line in open('approach'+rev+'.log') if line.startswith('POSE ')])
 assert len(a)==220
 for name,x,y in [('initial',0,60),('turn',60,100),('march',100,148),('halt',148,220)]:
  d=a[x:y]
  print(rev,name,'max slide/frame cm %.2f, median %.2f, minimum clearance cm %.2f, heading range %.3f, frames without contact %d'%(max(d[:,3])*100,np.median(d[d[:,5]>0,3])*100,min(d[:,4])*100,np.ptp(d[:,2]),sum(d[:,5]==0)))
