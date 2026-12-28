from pathlib import Path
import mmap,struct,sys
for p in sorted(Path('.').glob('r*.avi')):
 with p.open('rb') as f:
  mm=mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ)
  pos=332
  frames=[]
  last=None
  while pos+8<len(mm):
   tag,n=struct.unpack_from('<4sI',mm,pos)
   if pos+n+8>len(mm): break
   if tag==b'00db':
    this=mm[pos+8:pos+8+n]
    if this!=last:changes=len(frames)
    frames.append(pos)
    last=this
   elif tag!=b'01wb':print('bad',pos,tag);break
   pos+=8+n+n%2
  print(p,len(frames),changes,frames[changes+1] if changes+1<len(frames) else 0)
  Path(p.stem+'-last.jpg').write_bytes(last)
  if 'recover' in sys.argv and changes+1<len(frames)-100:
   with p.open('r+b') as dst:dst.truncate(frames[changes+1])
