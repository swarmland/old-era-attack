from cut import *
title('title.png',[(-640,'CS 1.6'),(-320,'+'),(0,'Age of Empires'),(320,'+'),(640,'Dota')],size=65)
sp.run(ff+sum([['-i',f'panel{q}.mp4'] for q in range(3)],[])+['-i','title.png','-filter_complex',''.join(f'[{q}:v]settb=1/30,setpts=N[v{q}];' for q in range(3))+'[v0][v1][v2]hstack=3,drawbox=638:0:4:ih:0xbf9256:t=fill,drawbox=1278:0:4:ih:0xbf9256:t=fill,pad=1920:1080:0:120[v];[v][3:v]overlay=0:0','-r','30']+enc+['intro2.mp4'],check=True)
title('title.png','Two villagers raise the cap from 15 to 60',size=54)
sp.run(ff+['-i','wide9.mp4','-i','title.png','-filter_complex','[0:v][1:v]overlay=0:0']+enc+['pop.mp4'],check=True)
title('title.png','OLD ERA ATTACK',size=65)
sp.run(ff+['-i','wide11.mp4','-i','title.png','-filter_complex',"[0:v][1:v]overlay=0:0:enable='gte(t,3)',fade=out:st=4.76:d=0.44"]+enc+['final.mp4'],check=True)
join(['intro2','intro5']+['pop' if i==9 else 'wide'+str(i) for i in range(11)]+['final'],'master')
out='../../recordings/promo/Old-Era-Attack-Demo.mp4'
sp.run(ff+['-i','master.mp4','-i','mix.wav','-c:v','copy','-c:a','aac','-b:a','192k','-movflags','+faststart',out],check=True)
sp.run(['ffprobe','-v','error','-show_entries','stream=nb_frames,duration,codec_name,r_frame_rate',out])
sp.run(ff+['-i',out,'-vf','scale=1280:720','-c:v','libx264','-threads','6','-preset','veryfast','-crf','22','-c:a','copy','-movflags','+faststart','share.mp4'],check=True)
