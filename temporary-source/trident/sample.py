import subprocess as sp
for i,t in enumerate([17.9,23,30,33,41,54,60,65,70]):
 sp.run(['ffmpeg','-y','-v','error','-ss',str(t),'-i','video.mp4','-vf','scale=412:-2','-frames:v','1',f'x{i}.jpg'])
sp.run('magick montage x?.jpg -tile 2x5 -geometry +0+0 review.jpg',shell=True)
