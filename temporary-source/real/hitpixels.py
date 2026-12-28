import numpy as np,subprocess
for k in ['orders','start','windup','burst','reaction','brace','recover','fight','clash','end']:
 d='pass' if k=='orders' else 'commandfight'
 a,b=[np.frombuffer(subprocess.check_output(['magick',d+str(n)+'/'+k+'.png','-depth','8','rgb:-']),np.uint8).reshape(-1,3).astype(int) for n in (217,218)]
 print(k,'pixels changed by >10/255',(abs(b-a).max(axis=1)>10).sum(),'brighter by >30/255 in all channels',((b-a).min(axis=1)>30).sum())
