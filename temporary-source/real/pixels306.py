from subprocess import check_output
import numpy as np
for n in (301,302,303,304,305,306):
 for pose in ('load','contact','recoil'):
  im=np.frombuffer(check_output(['magick','spar%d/army%s.png'%(n,pose),'-crop','64x65+555+300','-depth','8','RGB:-']),np.uint8).astype(float).reshape(65,64,3)
  m=(im[:,:,0]>196)&(im[:,:,1]>90)&(im[:,:,1]<233)&(im[:,:,0]-im[:,:,2]>87)
  print(n,pose,m.sum())
