import numpy as np
import soundfile as sf
from pathlib import Path
import sys
root=Path(sys.argv[1])
players=['crown','vale','sea','isles','den','stillwater','pursuit','siege']
def db(amp):return round(float(20*np.log10(max(amp,1e-10))),2)
def rms(x):return np.sqrt((x*x).mean())
ends=[]
for part in players:
 x,r=sf.read(root/(part+'.ogg'),dtype='float32')
 step=np.abs(x[0]-x[-1]).max()
 derivatives=np.abs(x[1:]-x[:-1]).max(axis=1)
 windows=x.reshape(-1,r*2,2)
 levels=10*np.log10((windows**2).mean(axis=(1,2)))
 print(f'{part} secs={len(x)/r:.2f} peak={db(abs(x).max())} mono delta={db(rms(x.mean(axis=1))/rms(x))} bar range={levels.min():.1f}..{levels.max():.1f} seam={db(step)} dB at {100*np.mean(derivatives<step):.1f} percentile',flush=True)
 assert np.isfinite(x).all() and len(x)==192*r and r==44100 and abs(x).max()<.9
 assert levels.min()>-40
 ends.append(np.concatenate([x[-r*3:],x[:r*3]]))
sf.write('.tmp/score/seams.wav',np.concatenate(ends),r)
streams=[sf.SoundFile(root/(part+'.ogg')) for part in players]
highest=0
peak=0
lo=99
hi=0
for bar in range(96):
 x=np.array([stream.read(2*r,dtype='float32') for stream in streams])
 # Conservative upper bound, allowing arbitrary crossfades, full regional
 # gain and both combat parts at full strength, even during release.
 upper=(np.sqrt((x[:6]**2).sum(axis=0))+.72*np.abs(x[6:]).sum(axis=0))*.5
 highest=max(highest,upper.max())
 stacked=(.71*x[:6]+.72*x[6:].sum(axis=0))*.5
 peak=max(peak,np.abs(stacked).max())
 for bed,fight in zip(x[:6],stacked):
  inc=db(rms(fight)/(.5*rms(bed)))
  lo=min(lo,inc);hi=max(hi,inc)
print('Max level at High, all battles:',db(peak),'dBFS; conservative upper bound:',db(highest),'dBFS. Battle RMS change per bar:',lo,hi)
