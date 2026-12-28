import subprocess as sp, numpy as np, wave,os
ff=['ffmpeg','-y','-v','error']
r=48000
mix=np.zeros((76*r,2))
def read(path,start,d):
 return np.frombuffer(sp.check_output(ff+['-ss',str(start),'-i',path,'-t',str(d),'-vn','-ar',str(r),'-ac','2','-f','f32le','-']),np.float32).reshape(-1,2)
def layer(y,start,gain,fadein=.02,fadeout=.08):
 a=round(start*r)
 t=np.arange(len(y))/r
 env=np.minimum(np.clip(t/fadein,0,1),np.clip((len(y)/r-t)/fadeout,0,1))
 mix[a:a+len(y)]+=y*(gain*env[:,None])
for part,a,b,vol in [('crown',0,11,.92),('pursuit',3,30,.64),('isles',9,21,.78),('vale',19,38,.73),('siege',25,33,.43),('pursuit',33,54,.59),('siege',36,53,.78),('sea',51,65,.93),('pursuit',53,59,.48),('den',63,73,.92),('siege',65,73,.76),('crown',71,76,.93)]:
 layer(read('../../music/'+part+'.ogg',20+a,b-a),a,vol,.04 if not a else 1.1,1.25)
for key,start,gain in [('start',0,.42),('rush',3.88,.24),('rush',9.85,.38),('blast',12.68,.34),('critical',15.54,.34),('reward',17.4,.27),('reload',18.94,.23),('rush',19.85,.36),('shield',21.7,.43),('storm',24.29,.26),('rush',25.95,.3),('rush',36.8,.37),('start',44,.35),('blast',47,.3),('victory',51.67,.28),('reward',57.65,.33),('build',60.14,.31),('build',61.35,.31),('build',63.52,.31),('roar',66.82,.45),('victory',72,.5)]:
 layer(read('../../sfx/'+key+'.ogg',0,3),start,gain)
shots=[]
def shot(src,n,count,card=None,effect=''):
 shots.append((src+'.avi',n,count,card,effect))
old='../attackfilm/vale'
shot(old,5,30,0)
shot('three',3,90)
shot('four',447,45)
shot('four',573,45)
shot('first',195,90)
shot('first',289,30,1)
shot('first',291,90)
shot('three',195,90)
shot('four',763,30,None,'crop=928:580:176:54,scale=1280:800,drawbox=x=966:y=207:w=231:h=57:color=0xffd68c@0.95:t=3,')
shot('four',796,60)
shot('three',415,30,2)
shot('three',387,90)
shot('four',639,60)
shot('four',699,60)
shot('four',3,90)
shot('four',99,90)
shot('two',195,90)
shot('two',300,60,3)
shot('two',291,150)
shot('first',203,60,4)
shot('two',447,90)
shot('four',195,90)
shot(old,633,90,5)
shot('two',639,90)
shot('two',735,180)
shot(old,664,90,6)
shot('four',291,150)
shot(old,634,120,7)
time=0
with open('clips.txt','w') as file:
 for i,(src,n,frames,card,effect) in enumerate(shots):
  name='clip%02d.mp4'%i
  print(time,src,n,frames,name,flush=True)
  print("file '"+name+"'",file=file)
  if card is None: layer(read(src,n/30,frames/30),time,.64)
  time+=frames/30
  if os.path.exists(name):continue
  cmd=ff+['-ss',str(n/30),'-i',src]
  graph='[0:v]'+effect+'scale=in_range=full:out_range=tv,format=yuv420p'
  if card!=None:
   cmd+=['-i',('card%d.png'%card if card<7 else '../attackfilm/title.png')]
   graph+=',crop=1088:680,scale=1280:800,boxblur=4:1,drawbox=c=0x031322@0.76:t=fill[bg];[bg][1:v]overlay=0:0,fade=in:d=0.1'
   if card==7:graph+=',fade=out:st=3.35:d=0.65'
  sp.run(cmd+['-filter_complex',graph,'-an','-frames:v',str(frames),'-c:v','libx264','-preset','veryfast','-crf','19','-pix_fmt','yuv420p',name],check=True)
assert time==76
mix=.92*np.tanh(mix*1.55)
with wave.open('mix.wav','wb') as w:
 w.setparams((2,2,r,0,'NONE',''));w.writeframes((mix*32767).astype('<i2').tobytes())
sp.run(ff+['-f','concat','-safe','0','-i','clips.txt','-i','mix.wav','-c:v','copy','-c:a','aac','-b:a','224k','-movflags','+faststart','../../recordings/promo/Old-Era-Attack-RTS-FPS-MOBA.mp4'],check=True)
