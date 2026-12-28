import sys,collections
for path in sys.argv[1:]:
 d=collections.defaultdict(lambda:[0,0,0]);bad=[];n=0
 for l in open(path):
  if not l.startswith('DUEL'):continue
  r,b,i,j,t,s,sec,w=l[5:].strip().split(',');n+=1
  if not 30<=float(sec)<=90:bad.append(l.strip())
  for a,k,o,win in [(r,i,b,'0'),(b,j,r,'1')]:
   for key in [a+k,a+k+'v'+o,a+k+'stage'+t]:
    d[key][0]+=int(w==win);d[key][1]+=1;d[key][2]+=float(sec)
 print(path,n,bad[:8])
 for key in sorted(d):
  if len(key)==2: print(key,*['%d/%d'%(d[key+x][0],d[key+x][1]) for x in ['','v0','v1','v2','stage0','stage1']],round(d[key][2]/d[key][1],1))
