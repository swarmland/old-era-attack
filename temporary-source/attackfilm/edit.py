import subprocess as sp, numpy as np, wave
cuts=[('raid',70,2),('vale',4,3),('vale',132,3),('vale',380,4),('vale',255,4),('raid',249,2),('raid',363,5),('raid',600,3),('vale',633,4)]
r=48000
def read(path,start,d):
 return np.frombuffer(sp.check_output(['ffmpeg','-loglevel','error','-i',path,'-ss',str(start),'-t',str(d),'-vn','-ar',str(r),'-ac','2','-f','f32le','-']),np.float32).reshape(-1,2)
mix=np.zeros((30*r,2))
def layer(y,start,gain,fadein=.02,fadeout=.08):
 a=round(start*r)
 t=np.arange(len(y))/r
 env=np.minimum(np.clip(t/fadein,0,1),np.clip((len(y)/r-t)/fadeout,0,1))
 mix[a:a+len(y)]+=y*(gain*env[:,None])
for part,a,b,vol in [('den',0,3,.78),('crown',1,9,.97),('pursuit',5,21,.68),('vale',7,17,.67),('siege',13,26,.86),('crown',25,30,1.12)]:
 layer(read('../../music/'+part+'.ogg',66+a,b-a),a,vol,.04 if not a else 1.2,1.5)
for key,start,gain in [('roar',.37,.53),('start',2,.32),('rush',7.8,.29),('roar',16,.4),('victory',26,.38)]:
 layer(read('../../sfx/'+key+'.ogg',0,3),start,gain)
clock=0
filters=[]
for i,(src,n,d) in enumerate(cuts):
 if i in [3,4,5,6,7]:layer(read(src+'.avi',n/30,d),clock,1.3 if src=='raid' else .71)
 clock+=d
 filters.append(f'[{int(src=="vale")}:v]trim=start_frame={n}:end_frame={n+d*30},setpts=PTS-STARTPTS[v{i}]')
mix=.92*np.tanh(mix*1.6)
print('rms',np.round(20*np.log10(mix.reshape(30,-1).std(axis=1)),1),flush=True)
with wave.open('mix.wav','wb') as w:
 w.setparams((2,2,r,0,'NONE',''));w.writeframes((mix*32767).astype('<i2').tobytes())
filters+=[''.join(f'[v{i}]' for i in range(len(cuts)))+f'concat=n={len(cuts)}:v=1:a=0,scale=in_range=full:out_range=tv,format=yuv420p[base]',
'[base][2:v]overlay=enable=between(t\\,2\\,4.99)[city]',
'[3:v]format=rgba,fade=in:st=2:d=0.3:alpha=1,fade=out:st=4.65:d=0.32:alpha=1[cap]',
'[city][cap]overlay=shortest=1,drawbox=x=0:y=0:w=iw:h=ih:c=0x03121e@0.66:t=fill:enable=gte(t\\,26)[dim]',
'[4:v]format=rgba,fade=in:st=26:d=0.38:alpha=1[title]',
'[dim][title]overlay=shortest=1,fade=out:st=29.45:d=0.55[out]']
cmd=['ffmpeg','-y','-v','error','-i','raid.avi','-i','vale.avi','-i','shade.png']
for name in ['vale','title']:cmd+=['-loop','1','-framerate','30','-i',name+'.png']
sp.run(cmd+['-i','mix.wav','-filter_complex',';'.join(filters),'-map','[out]','-map','5:a','-t','30','-c:v','libx264','-crf','16','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','224k','-movflags','+faststart','../../recordings/promo/Old-Era-Attack.mp4'],check=True)
