from pathlib import Path
import re
import numpy as np
import subprocess

def decode(filename):
 rgb=subprocess.check_output(['ffmpeg','-loglevel','error','-i',str(filename),'-f','rawvideo','-pix_fmt','rgb24','-'])
 return np.frombuffer(rgb,dtype=np.uint8).reshape((720,1152,3)).astype(float)

def telemetry(version):
 return [s for s in Path('commandfight'+version+'.log').read_text().splitlines() if s.startswith(('MARCH ','GOAL ','TIME ','FX ','PRINTS ','SHOT '))]

a=telemetry('75')
b=telemetry('76')
assert len([s for s in a if s.startswith("SHOT ")])==9
assert a==b,[(r,s) for r,s in zip(a,b) if r!=s]
print('All nine times, orders, goals, health, active effects and print counts matched.')
for label in ['start','windup','burst','reaction','brace','recover','fight','clash','end']:
 old=decode('commandfight75/'+label+'.png')
 new=decode('commandfight76/'+label+'.png')
 delta=(new-old).mean(axis=2)
 area=delta[176:485,300:816]
 print(label, 'region pixels changed by >12',int((abs(area)>12).sum()),'lighter',int((area>12).sum()),'darker',int((area< -12).sum()))
