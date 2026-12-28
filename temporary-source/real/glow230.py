from pathlib import Path
import numpy as np, subprocess
def rgb(f):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-loglevel','error','-i',str(f),'-f','rawvideo','-pix_fmt','rgb24','-']),dtype=np.uint8).reshape(720,1152,3).astype(float)
print("Pixels in central 84 x 60 at 1152 x 720 where red exceeds both other channels by more than 45 of 255. Excludes the standing caster.")
for n in [223,228,230]:
 for t in ['settle','late']:
  f=Path(f'coal{n}',f'army{t}.png')
  a=rgb(f)[321:381,534:618]
  excess=a[:,:,0]-a[:,:,1:].max(axis=2)
  print(f, int((excess>45).sum()),'of',excess.size)
