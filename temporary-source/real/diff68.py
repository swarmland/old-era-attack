from PIL import Image
import numpy as np
print('Frame, mean absolute max-channel difference, pixels >16 across image, pixels >16 around squad (x400–793 y270–415), mean positive RGB change within squad region, brightest increase')
for frame in ('start','windup','burst','reaction','brace','recover','fight','clash','end'):
 a,b=[np.array(Image.open(f'commandfight{n}/{frame}.png'),dtype=float)[:,:,:3] for n in (67,68)]
 dx=np.max(abs(a-b),axis=-1)
 region=(b-a)[270:415,400:793].mean(axis=-1)
 print(frame,round(dx.mean(),2),np.sum(dx>16),np.sum(dx[270:415,400:793]>16),round(np.maximum(0,region).mean(),3),round(region.max(),1))
