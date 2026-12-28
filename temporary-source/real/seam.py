import numpy as np,subprocess,sys
for f in sys.argv[1:]:
 im=np.frombuffer(subprocess.check_output(['magick',f,'-depth','8','RGB:-']),dtype=np.uint8).reshape(720,1152,3).astype(float)
 # The band desaturates orange to pale grey. Compare red minus blue
 # through the core against the per-row gradient of the two outer edges.
 chroma=im[:,:,0]-im[:,:,2]
 core=chroma[:,520:664].mean(axis=1)
 print(f,'red minus blue')
 print(' '.join(str(y)+'='+str(round(core[y],1)) for y in range(145,170)))
 jumps=np.abs(np.diff(core[145:170]))
 print('Largest change between adjacent rows', round(jumps.max(),2))
 if '207/' in f: assert jumps.max()>50
 else: assert jumps.max()<10
