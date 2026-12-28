from cut import *
title('team.png','4v4')
sp.run(ff+['-ss','0.3','-i','siege.avi','-i','team.png','-filter_complex','[0:v]split=2[a][b];[a]scale=320:200,crop=320:160,boxblur=12:2,eq=brightness=-0.18:saturation=0.65,scale=1920:960[bg];[b]scale=-2:960,setsar=1[fg];[bg][fg]overlay=(W-w)/2:0,pad=1920:1080:0:120[v];[v][1:v]overlay=0:0,setsar=1,format=yuv420p','-frames:v','90']+enc+['team.mp4'],check=True)
