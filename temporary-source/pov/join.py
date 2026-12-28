from pathlib import Path
import sys
import subprocess as s,time,json,shutil
out=Path('../../recordings/vale-5048')
marks=[(0,'Opening'),(85000,'Opening shrine fight'),(893000,'Tide reaches Craft'),(922000,'Ember reaches Craft'),(1648000,'Tide reaches Steel'),(1677000,'Ember reaches Steel'),(2190000,'Dragon spawns'),(2222200,'Dragon claimed'),(2404000,'Tide reaches Assault'),(2432000,'Ember reaches Assault'),(2595000,'Ember under siege'),(2624600,'Tide recall'),(2866000,'Ember gate falls'),(3001000,'Tide gate falls'),(3048000,'Victory'),(3052100,'')]
codec=['-c:v','h264_videotoolbox','-b:v','3800k'] if sys.argv[1]=='0' else ['-c:v','libx264','-threads','5','-preset','veryfast','-crf','19']
meta=Path('chapters'+sys.argv[1]+'.txt')
meta.write_text(';FFMETADATA1\n'+''.join(f'[CHAPTER]\nTIMEBASE=1/1000\nSTART={t}\nEND={end}\ntitle={title}\n' for (t,title),(end,_) in zip(marks,marks[1:])))
while True:
 completed=0
 for i in range(int(sys.argv[1]),8,2):
  base=('ember' if i<4 else 'tide')+'-'+['warrior','shooter','wizard','king'][i%4]
  final=out/(base+'.mp4')
  if final.exists():
   completed+=1
   continue
  parts=[Path(f'r{i}-{n:02}.mp4') for n in range(6)]
  if not all(f.exists() for f in parts):continue
  tmp=Path(base+'-tv.mp4')
  manifest=Path(f'r{i}.txt')
  manifest.write_text(''.join(f"file '{f}'\nduration {600 if j<5 else 52.1}\n" for j,f in enumerate(parts)))
  print('joining',base,flush=True)
  s.run(['ffmpeg','-nostdin','-v','error','-xerror','-threads','3','-f','concat','-safe','0','-i',manifest,'-f','ffmetadata','-i',meta,'-map','0:v','-map','0:a','-map_metadata','1','-map_chapters','1','-vf','scale=in_range=pc:out_range=tv,format=yuv420p','-color_range','tv','-g','30',*codec,'-af','aresample=async=1:first_pts=0','-c:a','aac','-b:a','96k','-movflags','+faststart','-t','3052.1',tmp],check=True)
  data=json.loads(s.check_output(['ffprobe','-v','error','-show_entries','stream=duration,nb_frames,width,height,pix_fmt,r_frame_rate,codec_name','-of','json',tmp]))
  print(data,flush=True)
  v,a=data['streams'][:2]
  assert (v['nb_frames'],v['width'],v['height'],v['codec_name'],v['pix_fmt'],a['codec_name'])==('30521',1280,800,'h264','yuv420p','aac')
  assert all(abs(float(k['duration'])-3052.1)<.06 for k in [v,a])
  s.run(['ffmpeg','-nostdin','-v','error','-xerror','-threads','3','-i',tmp,'-f','null','-'],check=True)
  tmp.rename(final)
  print('decoded',base,flush=True)
  for f in parts:f.unlink()
 if completed==4:break
 time.sleep(8)
