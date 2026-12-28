import subprocess,numpy as np
def frame(name):
 rgb=subprocess.check_output(['ffmpeg','-loglevel','error','-i','ground76/'+name+'.png','-f','rawvideo','-pix_fmt','rgb24','-'])
 return np.frombuffer(rgb,dtype=np.uint8).reshape((720,1152,3)).mean(axis=2)
base=frame('original')
for key in ['no_contacts','no_ao','no_ao_contacts','restored']:
 delta=frame(key)-base
 area=delta[415:625,370:810]
 print(key,'pixels differing by >5 in whole frame',int((abs(delta)>5).sum()),'mean increase in lower slope',round(area.mean(),2),'95th percentile',round(np.percentile(area,95),2),'maximum increase',round(area.max(),2))
