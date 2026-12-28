import numpy as np,soundfile as sf,subprocess
from pathlib import Path
names={24:'nylon',25:'steel',40:'violin',41:'viola',42:'cello',43:'bass',45:'pizz',46:'harp',47:'timp',48:'str',49:'slow',52:'choir',60:'horn',61:'brass',68:'oboe',69:'eng horn',70:'bassoon',71:'clarinet',73:'flute',75:'pan',77:'shaku',104:'sitar',105:'banjo',106:'shamisen',107:'koto',108:'kalimba',110:'fiddle',111:'shanai',14:'tubular',15:'dulcimer',8:'celesta',9:'bells'}
p=Path('.tmp/score')
with (p/'palette.notes').open('w') as f:
 for n,part in enumerate(names):
  for j,k in enumerate([50,62,69]):
   a=(n*3+j)*44100
   for b,v in [(a,80),(a+36500,0)]: print(b,part,k,v,0,60,file=f)
x,r=sf.read(p/'palette.caf')
for n,part in enumerate(names):
 print(part,n*3,names[part],*[round(10*np.log10(np.mean(x[j*r:(j+1)*r]**2)),1).item() for j in range(n*3,n*3+3)])
