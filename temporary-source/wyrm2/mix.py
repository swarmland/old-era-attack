import numpy as np,wave
rng=np.random.default_rng(721)
rate=44100
with wave.open('.tmp/island-film/score.wav') as f:
 f.setpos(34*rate)
 music=np.frombuffer(f.readframes(rate*24),'<i2').reshape(-1,2)/32768*.267
music[:rate]*=np.linspace(0,1,rate)[:,None]
def noise(t,width):
 x=np.convolve(rng.normal(size=len(t)),np.hanning(width),mode='same')
 return x/x.std()
def sound(at,duration,weight,fire=False):
 t=np.arange(int(rate*duration))/rate
 x=t/duration
 attack=np.minimum(1,x*(12 if fire else 5))
 envelope=attack*np.minimum(1,(1-x)*2.8)**1.7
 if fire:
  y=noise(t,86)*.49+noise(t,730)*.74+noise(t,6)*.093
 else:
  f=49+14*np.sin(x*4.1)+3*np.sin(t*11)+noise(t,265)*1.4
  phase=np.cumsum(f)*np.pi*2/rate
  y=sum(np.sin(phase*k+.18*k*np.sin(t*47))*k**-.87 for k in range(1,14))
  y+=noise(t,33)*.27+noise(t,150)*.56
  y*=.78+.22*np.sin(phase*.54)+.082*np.sin(t*68)
 i=int(at*rate)
 music[i:i+len(t)]+=np.tanh(y[:,None])*envelope[:,None]*weight
sound(3.53,1.9,.225)
sound(8.89,1.42,.173)
sound(9.45,1.56,.188,True)
for j in [12,13.25,15.98,17.25,18.5,22.,23.25]: sound(j,.65,.086,True)
sound(14.66,1.62,.18,True)
with wave.open('.tmp/wyrm2/mix.wav','wb') as out:
 out.setparams((2,2,rate,0,'NONE',''))
 out.writeframes((np.clip(music,-1,1)*32767).astype('<i2').tobytes())
