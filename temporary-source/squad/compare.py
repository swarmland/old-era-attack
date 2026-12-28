from pathlib import Path
import json, itertools, math
d=Path('recordings/return_test')
r=[]
for l in (d/'trace.jsonl').read_text().splitlines():
 try:r.append(json.loads(l))
 except:break
def stamp(s):return f'{s//60:02}:{s%60:02}'
print(len(r),r[-1]['s'],r[-1]['winner'])
for k in ['shrine','ready','dragon']:
 groups=[(x, stamp(next(g)['s'])) for x,g in itertools.groupby(r,lambda a:a[k]) if x!=-1]
 print(k,[x for x in groups[:4]],groups[-3:], [sum(x[0]==y for x in groups) for y in range(2)])
for t in ['gate','keep']:
 for i in range(2):
  print(t,i,[(stamp(next(a for a in r if a[t][i]<k)['s']) if any(a[t][i]<k for a in r) else '-') for k in [r[0][t][i],1]],r[-1][t][i])
for id in range(3):
 heroes=[a['heroes'][id] for a in r]
 away=[]
 for dead,grp in itertools.groupby(enumerate(heroes),key=lambda pair: pair[1][2]==0):
  group=list(grp)
  if dead:
   t=group[-1][0]+1
   q=next((j for j in range(t,len(heroes)) if math.dist(heroes[j][:2],[-395,240])>300 or heroes[j][2]==0),None)
   if q and heroes[q][2]>0:away.append(q-t)
 print(id,'end',heroes[-1],'gear',stamp(next(i for i,h in enumerate(heroes) if len(h[7])==4)),'dead',sum(not h[2] for h in heroes),'returns 300m',away,'immobile',sorted([(len(list(g)),p) for p,g in itertools.groupby(heroes,lambda h:tuple(h[:2]))],reverse=True)[:3])
print('losses',r[-1]['losses'])
