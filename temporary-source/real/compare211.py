import subprocess,numpy as np
def image(k):
 out=subprocess.check_output(['magick',k,'-depth','8','RGB:-'])
 return np.frombuffer(out,dtype=np.uint8).astype(float).reshape(720,1152,3)
for rev in [207,209,210,211]:
 for path,center in [('coal%d/armysettle.png',(569,362)),('ash%d/armysettle.png',(578,367)),('pass%d/after.png',(652,337))]:
  x,y=center
  rgb=image(path%rev)[y-56:y+56,x-76:x+76]
  r,g,b=rgb.transpose(2,0,1)
  dark=rgb.max(2)<32
  hot=(r>120)&(r>g*1.65)&(g>b*1.28)
  print(path%rev,'dark pixels',dark.sum(),'orange pixels',hot.sum())
