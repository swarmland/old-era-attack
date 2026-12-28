from PIL import Image
import numpy as np
for frame in ['fight','clash']:
 a,b,c=[np.array(Image.open('dust68/'+frame+suffix+'.png'),dtype=float)[:,:,:3] for suffix in ('','_off','_repeat')]
 for label,l,r in [('off',a,b),('repeat',a,c)]:
  d=np.max(abs(l-r),axis=-1)
  print(frame,label,'peak',int(d.max()),'nonzero',np.count_nonzero(d),'above 16',np.sum(d>16),'above 48',np.sum(d>48),'in formation region >16',np.sum(d[270:415,400:793]>16))
