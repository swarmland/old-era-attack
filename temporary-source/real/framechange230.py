from pathlib import Path
import numpy as np, subprocess
def rgb(f):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-loglevel','error','-i',str(f),'-f','rawvideo','-pix_fmt','rgb24','-']),dtype=np.uint8).reshape(720,1152,3).astype(float)
for base,old,new in [('coal',228,230),('coalLife',228,229)]:
 for f in sorted(Path(base+str(new)).glob('*.png')):
  a=rgb(f)
  b=rgb(Path(base+str(old),f.name))
  print(f,round(abs(a-b).mean(),2))
