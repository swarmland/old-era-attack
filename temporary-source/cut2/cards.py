import subprocess as sp
def make(i,head,sub,size):
 c=['magick','-size','2560x1600','xc:none','-gravity','center','-fill','#ffd48a','-draw','polygon 618,658 1188,656 1200,658 1188,660 polygon 1942,658 1372,656 1360,658 1372,660 polygon 1233,628 1261,648 1280,610 1299,648 1327,628 1313,674 1247,674 polygon 1248,682 1312,682 1311,687 1249,687','-font','/System/Library/Fonts/Supplemental/Georgia.ttf','-pointsize',str(size),'-kerning','10','-fill','#fff4dc','-annotate','+0+27',head]
 if sub:c+=['-font','/System/Library/Fonts/Optima.ttc','-pointsize','68','-kerning','13','-fill','#ffd48a','-annotate','+0+212',sub]
 sp.run(c+['-resize','50%','PNG32:card%d.png'%i],check=True)
for n,x in enumerate([('RTS','',232),('MEETS FPS','',191),('MEETS MOBA','',191),('4v4','FULL TEAM FIGHT',216),('THE GOAL','KILL THE ENEMY KING',190),('CAPTURE THE OASIS','TO GROW YOUR ARMY',152),('OR FIGHT NEUTRALS','FOR KEY RESOURCES',151)]):make(n,*x)
