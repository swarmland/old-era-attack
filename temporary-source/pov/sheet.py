import subprocess as s,sys
from pathlib import Path
name=sys.argv[1]
shots=[]
for z in sys.argv[2:]:
 i,t=map(int,z.split(','))
 src=Path(f'r{i}-{t//600:02}.mp4')
 if not src.exists():
  src=Path('../../recordings/vale-5048')/(('ember' if i<4 else 'tide')+'-'+['warrior','shooter','wizard','king'][i%4]+'.mp4')
 else: t=t%600
 jpg=f'{name}-{len(shots)}.jpg'
 s.run(['ffmpeg','-v','error','-y','-threads','2','-ss',str(t),'-i',src,'-frames:v','1','-vf','scale=520:-2','-q:v','3',jpg],check=True)
 shots.append(jpg)
s.run(['magick','montage','-font','/System/Library/Fonts/Supplemental/Arial.ttf',*shots,'-tile','2x','-geometry','+1+1',name+'.jpg'],check=True)
