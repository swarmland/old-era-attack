import numpy as np,subprocess
for k in ['lit','ambient']:
 raw=subprocess.check_output(['magick','remote215/'+k+'.png','-depth','8','RGB:-'])
 frame=np.frombuffer(raw,dtype=np.uint8).reshape(720,1152,3)
 print(k,'mean RGB on backstrap',frame[648:675,862:874,:].mean(axis=(0,1)).round(1))
