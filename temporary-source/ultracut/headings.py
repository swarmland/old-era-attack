import subprocess as sp
def mag(*args):
 return sp.check_output(['magick']+list(map(str,args)))
serif='/System/Library/Fonts/Supplemental/Georgia Bold.ttf'
reg='/System/Library/Fonts/Supplemental/Georgia.ttf'
sans='/System/Library/Fonts/Supplemental/Arial Narrow Bold.ttf'
def lettering(text,face,size,tracking,color,name):
 mag('-background','none','-fill',color,'-font',face,'-pointsize',size*2,'-kerning',tracking*2,'label:'+text,'-trim','+repage',name+'.png')
 return tuple(map(int,mag(name+'.png','-format','%w %h','info:').decode().split()))
gold='#ffcc59'
white='#fff9e9'
mag('-size','3840x384','gradient:#102636-#030d17','-fill','#193a4c','-draw','polygon 0,0 835,0 719,384 0,384','-fill','#dda944','-draw','polygon 819,0 826,0 711,384 704,384 rectangle 0,374 3839,383','-fill','#ffda83','-draw','polygon 65,140 115,173 147,106 179,173 229,140 205,228 89,228 polygon 91,238 203,238 199,250 95,250','base.png')
for i,t in enumerate(['OLD ERA','ATTACK']):
 sw,sh=lettering(t,reg,42,3 if not i else 5,white,'brand')
 mag('base.png','brand.png','-geometry',f'+{475-sw//2}+{140+98*i-sh//2}','-composite','base.png')
for i,(first,second,pt) in enumerate([('','RTS',156),('MEETS','FPS',134),('MEETS','MOBA',125),('4v4','FULL TEAM FIGHT',96),('GOAL','KILL THE ENEMY KING',85),('CAPTURE THE OASIS','TO GROW YOUR ARMY',71),('OR FIGHT NEUTRALS','FOR KEY RESOURCES',71)]):
 parts=[]
 for j,txt in enumerate([first,second]):
  if not txt: continue
  accent=(j==1 if i<3 or i==4 else j==0)
  size=pt if accent else (72 if i<3 else pt*.86)
  name=f'word{i}{j}'
  width,height=lettering(txt,serif if i<3 and accent else sans,size,3 if i<3 else 1.6,gold if accent else white,name)
  parts.append((name,width,height))
 gap=68 if i<3 else (113 if i in [3,4] else 48)
 total=sum(p[1] for p in parts)+(len(parts)-1)*gap
 x=2294-total//2
 args=['base.png']
 if x>1120:
  args+=['-fill','#daaf63','-draw',f'polygon 917,190 {x-99},187 {x-99},193 polygon {x-87},190 {x-72},176 {x-57},190 {x-72},204 polygon 3671,190 {4588-x+99},187 {4588-x+99},193 polygon {4588-x+87},190 {4588-x+72},176 {4588-x+57},190 {4588-x+72},204']
 if i in [3,4]:
  d=x+parts[0][1]+56
  args+=['-fill','#d89f46','-draw',f'polygon {d},171 {d+16},188 {d},205 {d-16},188']
 for name,width,height in parts:
  args+=[name+'.png','-geometry',f'+{x}+{188-height//2}','-composite']
  x+=width+gap
 print(i,total)
 mag(*args,'-resize','1920x192','-depth','8',f'band{i}.png')
mag(*[f'band{i}.png' for i in range(7)],'-append','-resize','900','proof.jpg')
