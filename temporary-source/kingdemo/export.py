from cut import *
import team
title('title.png','OLD ERA ATTACK',size=65)
sp.run(ff+['-i','wide12.mp4','-i','title.png','-filter_complex',"[0:v][1:v]overlay=0:0:enable='gte(t,3)',fade=out:st=4.76:d=0.44"]+enc+['final.mp4'],check=True)
join(['intro2','intro5']+['team' if i==1 else 'wide'+str(i) for i in range(12)]+['final'],'master')
out='../../recordings/promo/Old-Era-Attack-King-Demo.mp4'
sp.run(ff+['-i','master.mp4','-i','mix.wav','-c:v','copy','-c:a','aac','-b:a','192k','-movflags','+faststart',out],check=True)
sp.run(['ffprobe','-v','error','-show_entries','stream=nb_frames,duration,codec_name,r_frame_rate',out])
sp.run(ff+['-i',out,'-vf','scale=1280:720','-c:v','libx264','-threads','6','-preset','veryfast','-crf','22','-c:a','copy','-movflags','+faststart','share.mp4'],check=True)
