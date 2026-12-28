from pathlib import Path
import subprocess,numpy as np,sys
def read(f):
 return np.frombuffer(subprocess.check_output(['magick',f,'-depth','8','RGBA:-']),dtype=np.uint8).reshape(540,1440,4)
a=read('before212/armory.webp')
b=read('icon'+sys.argv[1]+'/shop.webp')
for slot in range(9):
 x=slot%3*480
 y=slot//3*180
 out=b[y:y+180,x:x+480]
 diff=(a[y:y+180,x:x+480]!=out).any(axis=2).sum()
 print('slot',slot,diff,'changed pixels')
 assert (diff>0)==(slot==4)
 if slot==4:
  mask=out[:,:,3]>128
  assert mask.sum()>5000 and not mask[:,[0,-1]].any() and not mask[[0,-1]].any()
