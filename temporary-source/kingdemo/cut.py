import subprocess as sp,os,sys
from pathlib import Path
ff=['ffmpeg','-y','-v','error','-filter_complex_threads','4']
font='/System/Library/Fonts/Supplemental/'
def title(path,txt,width=1920,height=120,size=61,small=False):
 args=['magick','game/ui/bindings.webp','-crop','608x116+637+244' if not small else '608x116+8+100','+repage','-resize',f'{width}x{height}!','-fill','#0b04048a','-colorize','55%','-stroke','none','-gravity','Center','-font',('game/ui/fonts/BarlowSemiBold.ttf' if small else font+'Georgia Bold.ttf'),'-pointsize',str(size)]
 for x,word in (txt if type(txt)==list else [(0,txt)]):
  args+=['-fill','#0a0500','-annotate',f'{x:+d}+3',word,'-fill','#f7c373' if word=='+' or small else '#ffe4a8','-annotate',f'{x:+d}-1',word]
 args+=['-fill','#ba8a50','-draw',f'rectangle 0,{height-3} {width},{height-2} rectangle 0,1 {width},2','-depth','8','PNG24:'+path]
 sp.run(args,check=True)
cols=[
 [('pickup',2,141,960,'TWO SNIPER KILLS'),('raid',3,96,960,'GRENADE'),('pickup',145,73,1366,'BUY + UPGRADE'),('pickup',218,54,1120,'RELOAD'),('pickup',285,86,976,'TARGET THE MAGE')],
 [('end',2,182,946,'SETTLEMENT   /   FARMS   /   WALLS'),('army',1,51,960,'TRAIN CAVALRY'),('army',52,51,960,'TRAIN INFANTRY'),('army',103,51,960,'TRAIN ARCHERS'),('army',154,115,960,'MARCH OUT')],
 [('army',274,114,1080,'MAGE   /   CAMP GUARDS'),('lane',10,78,1100,'WARRIOR   /   ADVANCE'),('army',395,140,985,'WARRIOR   /   ULTIMATE'),('clash',129,118,1040,'MAGE   /   ULTIMATE')],
 [('raid',104,150,890,'KING   /   BREACH THE GATE')],
 [('pickup',387,150,960,'SHOOTER   /   TOWER DUEL')],
 [('raid',297,150,1000,'WARRIOR   /   COURTYARD')]]
full=[('raid',447,90,'Goal: Kill the enemy king',0),
 ('siege',9,90,'4v4',0),('atlas',104,210,'Two home islands',1),
 ('tour',1,120,'One bridge to the mainland',0),
 ('atlas',317,135,'Two resource islands',1),
 ('tour',125,105,'Expand on Westwatch',0),
 ('clash',3,120,'Or fight on the mainland',0),
 ('atlas',462,165,'The fifth island: Eldergold',1),
 ('tour',266,105,'Raid the resource camps',0),
 ('tour',391,90,'Capture an oasis',0),
 ('tour',481,120,'Two villagers raise the cap from 15 to 60',0),
 ('atlas',633,120,'11 of 16 oases are on the mainland',1),
 ('army',542,156,'Fight for the springs',0)]
enc=['-c:v','libx264','-threads','6','-preset','veryfast','-crf','16','-pix_fmt','yuv420p','-an']
def shot(src,start,n,filters,out):
 import time
 log=Path(src+'.log')
 for i in range(480):
  if log.exists():
   if 'SCRIPT ERROR' in log.read_text(): raise RuntimeError(src)
   if 'Done recording' in log.read_text(): break
  time.sleep(1)
 sp.run(ff+['-threads','3','-ss',str(start/30),'-i',src+'.avi','-i','title.png','-filter_complex',filters+',setsar=1,format=yuv420p','-frames:v',str(n)]+enc+[out+'.mp4'],check=True)
def join(names,out):
 Path('list.txt').write_text(''.join("file '"+k+".mp4'\n" for k in names))
 sp.run(ff+['-f','concat','-safe','0','-i','list.txt','-c','copy',out+'.mp4'],check=True)
def render():
 movies=[]
 for i,(src,f,n,txt,atlas) in enumerate(full):
  k='wide'+str(i)
  movies.append(k)
  if Path(k+'.mp4').exists():continue
  print(k,txt,flush=True)
  title('title.png',txt,size=53 if len(txt)>27 else 62)
  filt='[0:v]split=2[a][b];[a]scale=320:200,crop=320:160,boxblur=12:2,eq=brightness=-0.18:saturation=0.65,scale=1920:960[bg];[b]'+('crop=1624:1072:148:64,' if atlas else '')+'scale=-2:960,setsar=1[fg];[bg][fg]overlay=(W-w)/2:0,pad=1920:1080:0:120[v];[v][1:v]overlay=0:0'
  shot(src,f,n,filt,k)
 for i,col in enumerate(cols):
  assert sum(s[2] for s in col)==(450 if i<3 else 150)
  keys=[]
  for j,(src,f,n,x,txt) in enumerate(col):
   k=f'col{i}_{j}'
   keys.append(k)
   if Path(k+'.mp4').exists():continue
   print(k,txt,flush=True)
   title('title.png',txt,640,60,33,True)
   shot(src,f,n,f'[0:v]crop=852:1200:{x-426}:0,scale=640:900,setsar=1,format=yuv420p[v];[1:v]format=yuv420p[t];[v][t]vstack=shortest=0',k)
  join(keys,'panel'+str(i))
  if i in [2,5]:
   title('title.png',[(-640,'CS 1.6'),(-320,'+'),(0,'Age of Empires'),(320,'+'),(640,'Dota')] if i==2 else 'Goal: Kill the enemy king',size=65)
   k='intro'+str(i)
   sp.run(ff+sum([['-i',f'panel{q}.mp4'] for q in range(i-2,i+1)],[])+['-i','title.png','-filter_complex',''.join(f'[{q}:v]settb=1/30,setpts=N[v{q}];' for q in range(3))+'[v0][v1][v2]hstack=3,drawbox=638:0:4:ih:0xbf9256:t=fill,drawbox=1278:0:4:ih:0xbf9256:t=fill,pad=1920:1080:0:120[v];[v][3:v]overlay=0:0']+enc+[k+'.mp4'],check=True)
   movies.append(k)
 join(movies[-2:]+movies[:-2],'video')
if __name__=='__main__':render()
