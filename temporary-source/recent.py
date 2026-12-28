import json,sys,csv,collections,statistics,glob
from pathlib import Path
rows=[]
for edition,n in [('before','10'),('after',sys.argv[1])]:
 for mode,tag in [('mixed','tune'+n),('control','ctrl'+n),('heroes','heroes'+n)]:
  count=36 if mode=='heroes' else 24
  data=sorted([json.loads(l[7:]) for f in glob.glob('.tmp/'+tag+'/*.log') for l in open(f) if l.startswith('RESULT ')],key=lambda r:(r['pair'],r['swap']))
  assert len(data)==2*count and [(x['pair'],x['swap']) for x in data]==[(i,j) for i in range(count) for j in [0,1]]
  assert all(a['east']==b['west'] and a['west']==b['east'] for a,b in zip(data[::2],data[1::2]))
  assert all(x['winner'] in [0,1] for x in data)
  if mode!='mixed':
   for x in data:
    assert [i for i in range(4) if x['west'][i]!=x['east'][i]]==([1 if x['pair']<12 else 3] if mode=='control' else [0 if x['pair']<18 else 2])
  print(edition,mode,collections.Counter(r['winner'] for r in data),statistics.median(r['seconds'] for r in data),sum(x['first']==x['winner'] for x in data),list(map(sum,zip(*(x['shrines'] for x in data)))))
  for x in data:
   rows.append(dict(build=edition,suite=mode,**x))
assert all((a['east'],a['west'])==(b['east'],b['west']) for a,b in zip(rows[:168],rows[168:]))
with open('balance-update.csv','w') as f:
 w=csv.DictWriter(f,fieldnames='build suite pair swap west east winner seconds first breach shrines levels deaths'.split(),lineterminator='\n')
 w.writeheader()
 w.writerows(rows)
