import subprocess as sp, numpy as np, wave,os
ff=['ffmpeg','-y','-v','error']
r=48000
mix=np.zeros((60*r,2))
def read(path,start,d):
 return np.frombuffer(sp.check_output(ff+['-ss',str(start),'-i',path,'-t',str(d),'-vn','-ar',str(r),'-ac','2','-f','f32le','-']),np.float32).reshape(-1,2)
def layer(y,start,gain,fadein=.02,fadeout=.08):
 a=round(start*r)
 t=np.arange(len(y))/r
 env=np.minimum(np.clip(t/fadein,0,1),np.clip((len(y)/r-t)/fadeout,0,1))
 mix[a:a+len(y)]+=y*(gain*env[:,None])
for part,a,b,vol in [('crown',0,10,.91),('pursuit',1,18,.64),('isles',8,19,.63),('vale',17,32,.78),('pursuit',17,36,.64),('siege',21,28,.49),('siege',31,47,.87),('crown',36,47,.63),('sea',45,56,.94),('pursuit',45,50,.57),('den',54,60,.84),('siege',54,60,.9)]:
 layer(read('../../music/'+part+'.ogg',36+a,b-a),a,vol,.04 if not a else .85,.88)
for key,start,gain in [('start',0,.35),('click',1,.2),('rush',2.88,.33),('bolt0',3.7,.34),('bolt1',4.26,.33),('blast',6.25,.2),('rush',8.85,.37),('blast',10.58,.39),('critical',13.56,.37),('reward',15.39,.29),('reload',16.82,.29),('rush',17.85,.39),('shield',18.84,.4),('clash1',20.2,.31),('storm',21.12,.28),('rush',22.94,.31),('blast',26.21,.38),('storm',29.28,.31),('blast',32.6,.37),('rush',33.82,.45),('clash2',34.91,.36),('rush',36.88,.34),('arc',38.42,.26),('blast',40.62,.37),('clash1',43.85,.31),('victory',45.32,.26),('reward',47.67,.24),('build',50,.26),('build',51.53,.27),('build',53.34,.27),('roar',54.95,.41),('flame',58,.32),('victory',59,.34)]:
 layer(read('../../sfx/'+key+'.ogg',0,min(2.5,60-start)),start,gain)
shots=[
 ('opening',3,90,0),('opening',99,90,0),('opening',195,90,0),
 ('finish',255,90,1),('opening',387,90,1),('opening',486,90,1),
 ('lane',4,210,2),('battle',220,90,2),('clash',137,90,2),('battle',414,90,2),
 ('clash',7,90,3),('lane',219,90,3),
 ('end',2,94,4),('finish',7,86,4),
 ('end',197,90,5),('end',292,180,5),('finish',99,150,6)]
time=0
with open('clips.txt','w') as file:
 for i,(src,n,frames,band) in enumerate(shots):
  src+='.avi'
  name='piece%02d.mp4'%i
  print(time,src,n,frames,name,flush=True)
  print("file '"+name+"'",file=file)
  layer(read(src,n/30,frames/30),time,.79)
  time+=frames/30
  if os.path.exists(name):continue
  graph='[0:v]scale=in_range=full:out_range=tv,format=yuv420p,pad=1280:888:0:88:color=0x976734[game];[game][1:v]overlay=0:0'
  if i==16: graph+=',fade=out:st=4.7:d=0.3'
  sp.run(ff+['-ss',str(n/30),'-i',src,'-i','band%d.png'%band,'-filter_complex',graph,'-an','-frames:v',str(frames),'-c:v','libx264','-preset','veryfast','-crf','18','-pix_fmt','yuv420p',name],check=True)
assert round(time,3)==60
mix=.92*np.tanh(mix*1.43)
mix[-14400:]*=np.linspace(1,0,14400)[:,None]
with wave.open('mix.wav','wb') as w:
 w.setparams((2,2,r,0,'NONE',''));w.writeframes((mix*32767).astype('<i2').tobytes())
sp.run(ff+['-f','concat','-safe','0','-i','clips.txt','-i','mix.wav','-c:v','copy','-c:a','aac','-b:a','224k','-movflags','+faststart','../../recordings/promo/Old-Era-Attack-Player-POV.mp4'],check=True)
