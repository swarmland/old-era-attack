import subprocess as sp
shots=[('valegame',2,87,'',''),('valegame',93,266,'KING','Build an armory and mobilize troops'),('valegame',273,445,'WARRIOR','Charge into the front line'),('valegame',454,628,'SHOOTER','Scope in for a critical hit'),('valegame',633,836,'WIZARD','Awaken a tree and raise a stone wall'),('valegame',871,1064,'BOT MATCH','Palace down. Defeat the King.')]
inputs=[]
filters=[]
streams=''
for i,(name,start,end,role,title) in enumerate(shots):
 inputs+=['-i',name+'.avi']
 k=len(inputs)//2-1
 vi=f'[{k}:v]trim=start_frame={start}:end_frame={end},setpts=PTS-STARTPTS,scale=in_range=full:out_range=tv,format=yuv420p'
 if role:
  sp.run(['magick','-size','580x50','xc:#0d1b29f5','-fill','#f5bf60','-draw','rectangle 0,0 4,49','-font','/System/Library/Fonts/Supplemental/Arial Bold.ttf','-pointsize','19','-annotate','+22+32',role,'-fill','#fff3d9','-font','/System/Library/Fonts/Supplemental/Arial.ttf','-pointsize','22','-annotate','+163+33',title,f'cap{i}.png'],check=True)
  inputs+=['-i',f'cap{i}.png']
  vi+=f"[clip{i}];[clip{i}][{k+1}:v]overlay=(W-w)/2:84:enable='between(t,0.10,2.8)'"
 if i==5: vi+=',fade=t=out:st=5.95:d=0.45'
 filters.append(vi+f'[v{i}]')
 filters.append(f'[{k}:a]atrim=start_sample={start*1600}:end_sample={end*1600},asetpts=PTS-STARTPTS,afade=t=in:d=0.025,afade=t=out:st={(end-start)/30-.1}:d=0.1[a{i}]')
 streams+=f'[v{i}][a{i}]'
filters.append(streams+'concat=n=6:v=1:a=1[v][a]')
sp.run(['ffmpeg','-loglevel','error','-y']+inputs+['-filter_complex',';'.join(filters),'-map','[v]','-map','[a]','-c:v','libx264','-preset','fast','-crf','17','-pix_fmt','yuv420p','-r','30','-c:a','aac','-b:a','192k','-movflags','+faststart','../Crownfall-autumn.mp4'],check=True)
