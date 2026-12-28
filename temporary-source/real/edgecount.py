import subprocess, numpy as np
from pathlib import Path
def measure(path):
 a=np.frombuffer(subprocess.check_output(['magick',path,'-depth','8','rgb:-']),np.uint8).reshape(720,1152,3).astype(int)
 boxes=[(5,3,47,51),(945,120,1136,289),(990,312,1132,378),(50,4,128,34)]
 nums=[]
 for x,y,u,v in boxes:
  c=a[y:v,x:u].mean(2)
  mid=np.median(np.lib.stride_tricks.sliding_window_view(c,(5,5)),axis=(2,3))
  mask=(mid>125)&(mid-c[2:-2,2:-2]>14.)
  nums.append(int(mask.sum()))
 print(path,nums,'total',sum(nums))
 return sum(nums)
if __name__=='__main__':
 for n in [219,221,222,223]:
  f=f'gradeGrove{n}/firstwood.png'
  if Path(f).is_file():measure(f)
