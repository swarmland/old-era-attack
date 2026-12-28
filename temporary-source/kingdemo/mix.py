from cut import *
import numpy as np,zipfile, wave
out=Path('../../recordings/promo')
out.mkdir(exist_ok=True,parents=True)
r=48000
N=int(74.2*r)
mix=np.zeros((N,2))
def read(file,start,d):
 return np.frombuffer(sp.check_output(ff+['-ss',str(start),'-i',file,'-t',str(d),'-vn','-ar',str(r),'-ac','2','-f','f32le','-']),np.float32).reshape(-1,2)
def layer(y,start,gain,fadein=.017,fadeout=.06):
 a=round(start*r)
 y=y[:N-a]
 t=np.arange(len(y))/r
 env=np.minimum(np.clip(t/fadein,0,1),np.clip((len(y)/r-t)/fadeout,0,1))
 mix[a:a+len(y)]+=y*(gain*env[:,None])
def write(f,y):
 with wave.open(str(f),'w') as w:
  w.setparams((2,2,r,0,'NONE','NONE'))
  w.writeframes((32767*np.clip(y,-1,1)).astype('<i2').tobytes())
for i,col in enumerate(cols):
 t=0 if i<3 else 15
 for src,f,n,x,txt in col:
  layer(read(src+'.avi',f/30,n/30),t,[.7,.3,.39,.35,.54,.35][i])
  t+=n/30
t=20
for src,f,n,txt,atlas in full:
 if not atlas:layer(read(src+'.avi',f/30,n/30),t,.59)
 t+=n/30
for track,a,b,v in [('crown',0,17,.77),('pursuit',2,22,.7),('siege',12,23,.85),('isles',20,42,.75),('sea',26,36,.55),('vale',34,48,.62),('pursuit',41,48,.78),('sea',46,57,.7),('isles',47,68,.6),('crown',55,74.2,.68),('siege',65,74.2,.82)]:
 layer(read('game/music/'+track+'.ogg',24+a,b-a),a,v,.05 if a==0 else .7,.76)
for key,t in [('start',0),('critical',1.12),('critical',3.34),('blast',6.28),('click',8.6),('reward',9.65),('reload',10.38),('rush',14.72),('blast',16.25),('critical',18.38),('rush',20.76),('click',24),('rush',30.84),('click',35),('build',40.5),('rush',42.82),('click',47),('reward',52.53),('click',56.9),('reward',59),('click',63),('rush',66.77),('storm',69.33),('victory',70.6)]:
 if t>=20: t+=2
 layer(read('game/sfx/'+key+'.ogg',0,2),t,.28)
layer(read('game/sfx/victory.ogg',0,2),21.06,.38)
mix*=.043/max(.001,np.std(mix))
bed=mix
mix=np.zeros_like(mix)
vo=read('nico.mp3',0,39)
points=[0,3.04,5.49,7.8,11.98,14.95,19.65,25.24,27.74,32.88,35.59,38.04]
times=[.32,15.24,21.32,25.97,35.2,39.6,47.63,55.85,58.39,63.52,67.28]
times=[t+2 if t>20 else t for t in times]
names=['Opening','King','Four-v-four','Home-islands','Resource-islands','Expansion','Eldergold','Oasis','Population','Springs','Final-fight']
env=np.ones(N)
with zipfile.ZipFile(out/'Nico-King-Demo.zip','w',zipfile.ZIP_DEFLATED) as z:
 for i,t in enumerate(times):
  y=read("alternate.mp3",0,3.68) if i==0 else vo[round(r*points[i]):round(r*points[i+1])]
  f='%02d-%s.wav'%(i+1,names[i])
  write(f,y)
  z.write(f)
  layer(y,t,min(2.2,(.082 if i==0 else .095)/np.std(y)),.004,.01)
  a=round(r*t)
  b=a+len(y)
  env[a:b]=.32
  for idx,vals in [(slice(a-12000,a),np.linspace(1,.32,12000)),(slice(b,b+22000),np.linspace(.32,1,22000))]:
   env[idx]=np.minimum(env[idx],vals)
 write('Nico-timed.wav',mix)
 z.write('Nico-timed.wav')
print(np.std(bed),np.std(mix),np.max(abs(mix)))
write('mix.wav',.95*np.tanh((mix+bed*env[:,None])*1.6))
