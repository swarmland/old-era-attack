import glob,collections
for f in glob.glob('.tmp/score/*.notes'):
 if 'palette' in f: continue
 parts=set()
 errs=collections.Counter()
 for line in open(f):
  t,p,k,v,*_=map(int,line.split())
  if v:
   if (p,k) in parts: errs[p]+=1
   parts.add((p,k))
  else: parts.discard((p,k))
 print(f,errs)
