from pathlib import Path as P
import numpy as np, soundfile as sf
import runpy
root=P('.tmp/real')
new=runpy.run_path(str(root/'foley339/surface.py'))
for i in range(3):
 new['stride'](i); new['hoof'](i)
clips=[]
for key in ['hoof','clop','wade']:
 for n in [338,339]:
  bank=root/f'foley{n}'
  for i in [0,1,2,0]:
   wave,sr=sf.read(bank/f'{key}{i}.ogg')
   clips.append(np.pad(wave,(0,int(.36*sr)-len(wave))))
  clips.append(np.zeros(int(.29*sr)))
sf.write(root/'ear.wav',np.concatenate(clips),sr)
