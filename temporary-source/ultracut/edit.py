import os,time,subprocess as sp
from pathlib import Path
ff=['ffmpeg','-y','-v','error']
def frames(p):
 return int(sp.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','stream=nb_frames','-of','csv=p=0',str(p)]))
shots=[
 ('opening',3,90,0),('opening',99,90,0),('opening',195,90,0),
 ('finish',255,90,1),('opening',387,90,1),('opening',486,90,1),
 ('lane',4,210,2),('battle',220,90,2),('clash',137,90,2),('battle',414,90,2),
 ('clash',7,90,3),('lane',219,90,3),
 ('end',2,94,4),('finish',7,86,4),
 ('end',197,90,5),('end',292,180,5),('finish',99,150,6)]
out=Path('../../recordings/promo')
target=out/'Old-Era-Attack-Ultra.mp4'
short=out/'Old-Era-Attack-Ultra-Share.mp4'
prev=out/'Old-Era-Attack-Player-POV.mp4'
def encode(i):
 src,n,length,band=shots[i]
 source=src+'.avi'
 assert frames(source)>=n+length
 name='clip%02d.mp4'%i
 if Path(name).is_file() and frames(name)==length:return
 print('Encoding',i,src,n,length,flush=True)
 graph='[0:v]scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p,pad=1920:1392:0:192[game];[1:v]scale=out_color_matrix=bt709,format=yuv420p[title];[game][title]overlay=0:0'
 if i==16: graph+=',fade=out:st=4.7:d=0.3'
 sp.run(ff+['-ss',str(n/30),'-i',source,'-i',f'band{band}.png','-filter_complex',graph,'-an','-frames:v',str(length),'-c:v','libx264','-preset','fast','-crf','17','-threads','7','-pix_fmt','yuv420p','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709',name],check=True)
 assert frames(name)==length
for src in ['opening','finish','lane','clash','battle','end']:
 for _ in range(190):
  log=Path(src+'.log')
  if log.is_file():
   data=log.read_text()
   if 'ERROR:' in data: raise ValueError(data[:900])
   if 'Done recording movie' in data:break
  time.sleep(2)
 else:raise RuntimeError(src)
 for i,row in enumerate(shots):
  if row[0]==src:encode(i)
Path('list.txt').write_text(''.join("file 'clip%02d.mp4'\n"%i for i in range(len(shots))))
sp.run(ff+['-f','concat','-safe','0','-i','list.txt','-i',str(prev),'-map','0:v','-map','1:a','-c','copy','-movflags','+faststart',str(target)],check=True)
assert frames(target)==1800
print('Full resolution complete',flush=True)
for phase in [1,2]:
 sp.run(ff+['-i',str(target),'-vf','scale=1280:928:flags=lanczos','-c:v','libx264','-b:v','6100k','-pix_fmt','yuv420p','-preset','fast','-pass',str(phase)]+(['-an','-f','null','-'] if phase==1 else ['-c:a','copy','-movflags','+faststart',str(short)]),check=True)
assert frames(short)==1800
print('Share copy complete',flush=True)
import base64
player=Path('player.html').read_text().replace('ENCODED_VIDEO',base64.b64encode(short.read_bytes()).decode())
target.with_suffix('.html').write_text(player)
print('Player complete')
