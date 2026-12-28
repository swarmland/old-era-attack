import subprocess as sp, pathlib
from cut import cols,full
p=pathlib.Path('../../recordings/promo/Old-Era-Attack-King-Demo.mp4')
def probe(src):
 return int(sp.check_output(['ffprobe','-v','error','-select_streams','v','-of','csv=p=0','-show_entries','stream=nb_frames',str(src)]))
for i,col in enumerate(cols):
 name=f'panel{i}.mp4'
 assert probe(name)==sum(s[2] for s in col),name
for i,(_,_,n,txt,_) in enumerate(full):
 name='team.mp4' if i==1 else f'wide{i}.mp4'
 assert probe(name)==n,name
assert probe(p)==2226
print('frame counts passed')
files=[]
for i,t in enumerate([1.28,3.44,6.5,8.8,11.4,13.6,18.7,21.8,24.5,32,35,40,44,47,54,56,62,67,71,73]):
 file=f'proof{i}.jpg'
 files.append(file)
 sp.run(['ffmpeg','-y','-v','error','-threads','3','-ss',str(t),'-i',str(p),'-vf','scale=288:162','-frames:v','1',file],check=True)
sp.run(['magick','montage','-font','game/ui/fonts/BarlowSemiBold.ttf',*files,'-geometry','+0+0','-tile','4x5','proof.jpg'],check=True)
