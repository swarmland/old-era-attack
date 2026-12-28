import numpy as np
import soundfile as sf
from pathlib import Path
folder=Path('.tmp/score')
r=44100
def read(f):
 x,rate=sf.read(f,dtype='float32')
 assert rate==r
 return x.mean(axis=1)
def offset(audio,source,mid):
 a=mid-r//4
 b=a+r//2
 sig=audio[a:b]
 n=2**18
 ref=source[(np.arange(n)+mid-n//2)%len(source)]
 z=np.fft.irfft(np.fft.rfft(sig,n).conj()*np.fft.rfft(ref,n))
 k=z.argmax()
 v=np.take(ref,np.arange(len(sig))+k,mode='wrap')
 conf=np.dot(sig,v)/(np.linalg.norm(sig)*np.linalg.norm(v))
 return k+(mid-n//2)-a,conf
x=[read(folder/f'align{n}.wav') for n in range(2)]
y=[read(f'music/{n}.ogg') for n in ('crown','vale')]
size=min(map(len,x))
# Find one well-lit overlap for each pair of streams.
power=[(v[:size//4410*4410].reshape(-1,4410)**2).mean(axis=1) for v in x]
both=np.sqrt(np.minimum(*power))
idx=np.flatnonzero(both>.009)
groups=np.split(idx,np.flatnonzero(np.diff(idx)>6)+1)
dist=[]
for group in groups:
 if len(group)<5:continue
 t=group[len(group)//2]
 center=t*4410
 result=[offset(audio,src,center) for audio,src in zip(x,y)]
 delta=(result[1][0]-result[0][0])*1000/r
 print(f'{t/10:6.1f}s: {result[0][0]:6} {result[1][0]:6} samples; {delta:7.3f}ms (corr {result[0][1]:.4f} {result[1][1]:.4f})')
 if min(a[1] for a in result)>.75: dist.append(abs(delta))
print('Reliable pairs:',len(dist),'abs ms median, p95, max:',np.percentile(dist,[50,95,100]))
