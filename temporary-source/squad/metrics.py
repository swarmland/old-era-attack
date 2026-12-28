from pathlib import Path
import json,statistics,itertools,math
for folder in ['squad','return_test']:
 rows=[]
 for s in Path('recordings',folder,'trace.jsonl').read_text().splitlines():
  try: rows.append(json.loads(s))
  except ValueError: pass
 end=rows[-1]
 print(folder,'winner',end['winner'],'time',end['s'],'shrine wins',[(side,sum(1 for k,g in itertools.groupby(r['shrine'] for r in rows) if k==side)) for side in (0,1)])
 for i in range(3):
  walks=[]; start=None; last=None
  for r in rows:
   h=r['heroes'][i]
   dist=math.dist(h[:2],[-395,240])
   if last==0 and h[2]>0 and dist<15:start=r['s']
   if h[2]==0:start=None
   if start!=None and dist>=300:
    walks.append(r['s']-start)
    start=None
   last=h[2]
  print(i,len(walks),statistics.median(walks),'deaths',end['heroes'][i][5])
 print('HP',end['keep'], 'dragon',end['dragon'])
