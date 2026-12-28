import numpy as np
for n in [243,254,255,256]:
 a=np.array([[float(v) for v in row.split()[1:-1]] for row in open(f'traverse{n}.log') if row.startswith('BOOT ')])
 assert len(a)==1008
 for label,rows in [('all',a),('start',a[a[:,2]==0]),('later',a[a[:,2]>0])]:
  z=rows[:,3]*100
  print(n,label,len(z),'low, 1%, median, 99%, max',np.round(np.percentile(z,[0,1,50,99,100]),2),'absolute mean %.2f'%(np.mean(abs(z))),'outside +/- 3 cm',sum(abs(z)>.03*100),'outside +/- 5 cm',sum(abs(z)>5))
