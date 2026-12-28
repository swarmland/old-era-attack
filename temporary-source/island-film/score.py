import numpy as np,wave
from math import tau
rng=np.random.default_rng(294)
rate=44100
track=np.zeros((rate*58,2))
def add(at,x,pan):
    i=round(at*rate)
    n=min(len(x),len(track)-i)
    track[i:i+n]+=x[:n,None]*np.sqrt([1-pan,pan])
def chord(at,dur,notes):
    t=np.arange(int((dur+1.8)*rate))/rate
    for j,n in enumerate(notes):
        f=440*2**((n-69)/12)
        env=np.minimum(t/.65,1)*np.clip((dur+1.8-t)/1.94,0,1)**2
        for cents in [-.003,0,.003]:
            p=tau*f*(1+cents)*t+.026*np.sin(t*27)+rng.uniform(0,6)
            sound=sum(np.sin(p*h+rng.uniform(0,6))*h**-1.53 for h in range(1,9))
            add(at,sound*env*(.06 if j==0 else .032),rng.uniform(.13,.87))
def harp(at,n,g):
    t=np.arange(3*rate)/rate
    f=440*2**((n-69)/12)
    y=sum(np.sin(tau*t*f*i*(1+.00012*i*i))*np.exp(-(1.48+.55*i)*t)/i for i in range(1,7))
    add(at,y*np.minimum(t*180,1)*g,rng.uniform(.18,.82))
def drum(at,g):
    t=np.arange(rate)/rate
    y=np.sin(tau*(46*t+2.34*(1-np.exp(-22*t))))+.29*np.sin(tau*91*t)
    y+=np.convolve(rng.normal(size=rate),np.ones(10)/5,mode='same')*np.exp(-31*t)
    add(at,g*y*np.minimum(t*240,1)*np.exp(-6.2*t),.5)
D=[38,45,53,57,64]; B=[34,41,53,57,62]; C=[36,43,52,55,62]; G=[31,43,50,58,65]; A=[33,45,52,55,61]
for at,dur,notes in [(0,5,D),(5,3,B),(8,2,C),(10,3,D),(13,2,G),(15,3,B),(18,2,C),(20,3,D),(23,2,C),(25,2,B),(27,2,A),(29,3,G),(32,2,B),(34,3,D),(37,2,C),(39,4,[26,38,45,53]),(43,2,A),(45,3,D),(48,2,B),(50,2,G),(52,2,A),(54,4,[26,38,45,57,62])]:
    chord(at,dur,notes)
    drum(at,.31 if at in [0,5,15,20,29,39,45,54] else .18)
    if at!=39:
        for j in range(dur*2):
            if at==54 and j>2: break
            if j%4==3 and at<20: continue
            harp(at+j*.5,notes[[1,3,4,2,3,2,4,3][j%8]]+12,.092 if j%2==0 else .053)
    if 20<=at<29 or 43<=at<54:
        for j in range(1,dur): drum(at+j,.13)
        drum(at+dur-.5,.09)
for j in range(9):
    delay=int(rate*(.084+.064*j))
    track[delay:]+=track[:-delay,::-1]*(.18*.82**j)
track/=np.max(abs(track))
with wave.open('score.wav','wb') as out:
    out.setparams((2,2,rate,0,'NONE',''))
    out.writeframes((track*31000).astype('<i2').tobytes())
with open('chapters.txt','w') as f:
    print(';FFMETADATA1\ntitle=Crownfall | Tides of the Crown\ncomment=Scripted solo gameplay and cinematic cameras captured in Godot. Original music added for this demo.',file=f)
    for a,b,title in zip([0,5,15,20,29,39,45],[5,15,20,29,39,45,58],['The crossing','King • Fortify Tide','The fleet','Warrior • Hold the bridge','Wizard • Shape the riverbank','Veyra awakens','Shooter • Dragon raid']):
        print(f'[CHAPTER]\nTIMEBASE=1/1000\nSTART={a*1000}\nEND={b*1000}\ntitle={title}',file=f)
