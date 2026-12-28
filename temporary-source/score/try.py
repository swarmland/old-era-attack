from instruments import RATE,render
import soundfile as sf
events=[]
for bar,p in enumerate(['lute','psaltery','pipe','dum','tak','seeds']):
 for i,k in enumerate([50,57,65,62,69,65,57,64,69,73,76,69]):
  if p in ('dum','tak'): k=[38,45,45,38,45,38][i%6]+(10 if p=='tak' else 0)
  events.append(((12*bar+i)*14700,p,int(RATE*{'lute':1.6,'psaltery':2.,'pipe':.36,'dum':.9,'tak':.6,'seeds':.11}[p]),k,80 if i%3==0 else 63,0))
x=render(events,10,26*RATE)
for i in range(6):
 y=x[4*i*RATE:(4*i+4)*RATE]
 print(i,(y**2).mean()**.5,abs(y).max())
sf.write('.tmp/score/try.wav',x*8,RATE)
