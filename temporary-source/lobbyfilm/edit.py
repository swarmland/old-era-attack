import subprocess as sp, re, pathlib, sys
take='roster'
log=pathlib.Path(take+'.log').read_text()
marks=[(int(f),who,msg) for f,who,msg in re.findall(r'MARK (\d+) ([^|\n]+)\|([^\n]+)',log)]
clicks=[int(f) for f in re.findall(r'CLICK (\d+)',log)]
total=int(re.search(r'COMPLETE (\d+)',log)[1])
assert len(marks)==12 and total>810 and len(clicks)==13,(len(marks),total,len(clicks))
with open('lower.rgb','wb') as out:
 for i,(start,who,caption) in enumerate(marks):
  end=marks[i+1][0] if i<len(marks)-1 else total
  strip=sp.check_output(['magick','-size','1280x84','xc:#190f0b','-fill','#b9894e','-draw','rectangle 0,0 1279,1 rectangle 224,19 225,65','-font','../../ui/fonts/Cinzel.ttf','-pointsize','22','-fill','#ffda8d','-annotate','+26+51',who.upper(),'-font','../../ui/fonts/BarlowMedium.ttf','-pointsize','26','-fill','#fff0d6','-annotate','+255+51',caption,'-depth','8','rgb:-'])
  assert len(strip)==1280*84*3,len(strip)
  for _ in range(end-start):out.write(strip)
args=['ffmpeg','-loglevel','error','-y','-i',take+'.avi','-f','rawvideo','-pixel_format','rgb24','-video_size','1280x84','-framerate','24','-i','lower.rgb','-i','../../music/crown.ogg']
filters=['[0:v]scale=in_range=full:out_range=tv,format=yuv420p[top]','[1:v]format=yuv420p[bottom]',f'[top][bottom]vstack=shortest=1,trim=start_frame=3,setpts=PTS-STARTPTS,fade=out:s={total-16}:n=12[video]',f'[2:a]volume=0.58,afade=in:d=0.6,afade=out:st={total/24-1.7}:d=1.5[score]']
labels='[score]'
for i,f in enumerate(clicks):
 args+=['-i','../../sfx/'+('start' if i==len(clicks)-1 else 'click')+'.ogg']
 filters.append(f'[{3+i}:a]volume=0.42,adelay={round((f-3)*1000/24)}:all=1[c{i}]')
 labels+=f'[c{i}]'
filters.append(labels+f'amix=inputs={len(clicks)+1}:normalize=0,alimiter=limit=0.91:level=0[sound]')
args+=['-filter_complex',';'.join(filters),'-map','[video]','-map','[sound]','-t',str((total-3)/24),'-c:v','libx264','-crf','16','-preset','fast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart','../../recordings/Multiplayer-Role-Selection.mp4']
sp.run(args,check=True)
