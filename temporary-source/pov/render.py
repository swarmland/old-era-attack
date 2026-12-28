from pathlib import Path
import subprocess as sp, json,time,sys,re,shutil
d=Path('.tmp/pov')
role=int(sys.argv[1])
offset=int(sys.argv[2]) if len(sys.argv)>2 else 0
for n in list(range(offset,6))+list(range(offset)):
 start=n*6000
 key=f'r{role}-{n:02}'
 avi=d/(key+'.avi')
 mp=d/(key+'.mp4')
 log=d/(key+'.log')
 if mp.exists(): continue
 if role>=6:
  try: (d/(key+'.active')).mkdir()
  except FileExistsError: continue
 if avi.exists(): raise RuntimeError('take exists')
 while shutil.disk_usage('.').free<4*1024**3: time.sleep(10)
 print('capture',key,flush=True)
 sp.run(['bash',d/'take.sh',key,str(role),str(start+6000),'1','1',str(start)],check=True)
 text=log.read_text()
 if 'ERROR' in text or 'DONE ' not in text: raise RuntimeError(text[-900:])
 frames=int(re.search(r'DONE \d+ (\d+)',text)[1])-start
 assert frames>0 and frames<=6000
 final=bool(re.search('winner [01]',text))
 tmp=d/(key+'-work.mp4')
 sp.run(['ffmpeg','-nostdin','-loglevel','error','-xerror','-i',avi,'-t',str(frames/10),'-pix_fmt','yuv420p','-c:v','libx264','-threads','3','-preset','veryfast','-crf','21','-g','30','-c:a','aac','-b:a','96k','-movflags','+faststart',tmp],check=True)
 got=sp.check_output(['ffprobe','-v','error','-select_streams','v','-show_entries','stream=nb_frames','-of','csv=p=0',tmp])
 assert int(got)==frames,(got,frames)
 tmp.rename(mp)
 print('verified',key,frames,flush=True)
 avi.unlink()
 if final and not offset: break
