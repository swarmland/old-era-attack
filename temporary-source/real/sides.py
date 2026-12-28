from pathlib import Path
import struct
def load(path):
 result=[]
 with open(path,'rb') as f:
  for i in range(9):
   size=struct.unpack('<I',f.read(4))[0]
   result.append(f.read(size))
   assert len(result[-1])==size
  assert not f.read()
 return result
a=load('before212/arc.shade')
b=load('../../art/armory/arc.shade')
for i in range(9):
 print(i,len(a[i]),len(b[i]),a[i]==b[i])
 assert (a[i]==b[i])==(i!=4)
