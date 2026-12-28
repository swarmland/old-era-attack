import subprocess as sp,re
from pathlib import Path
def run(*a):sp.run(['magick',*a],check=True)
d=Path('.tmp/concepts')
names=re.findall(r"^\['(.*?)','(.*?)','",Path('art/interface/concepts/index.html').read_text(),re.M)[:10]
for j in range(2):
 files=[]
 for i,(name,ref) in enumerate(names):
  dest=str(d/f'panel{i}.jpg')
  run(str(d/f'{i}{j}.jpg'),'-resize','680x383','-background','#191a1c','-gravity','north','-splice','0x48','-font','ui/fonts/BarlowSemiBold.ttf','-pointsize','23','-gravity','NorthWest','-fill','#efdbb1','-annotate','+14+9',f'{i+1:02}   {name}','-gravity','NorthEast','-fill','#b4b8b8','-pointsize','19','-annotate','+14+12',ref,'-quality','94',dest)
  files.append(dest)
 run('montage','-font','ui/fonts/Cinzel.ttf',*files,'-background','#0e0f10','-tile','2x5','-geometry','+6+6','-quality','92','art/interface/concepts/'+['menus','huds'][j]+'.jpg')
