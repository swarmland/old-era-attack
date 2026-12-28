from pathlib import Path
from statistics import median
def rows(path):
 d={}
 for line in Path(path).read_text().splitlines():
  if line.startswith('DUEL '):
   *k,s,w=line[5:].split(',')
   d[tuple(map(int,k))]=(s,w)
 assert len(d)==220
 return d
a=rows('.tmp/pre')
b=rows('.tmp/confirm')
assert a.keys()==b.keys()
out=Path('hero-balance.csv').read_text().splitlines()[0]+'\n'
for k in a: out+=','.join(map(str,(*k,*a[k],*b[k])))+'\n'
Path('lineage-balance.csv').write_text(out)
for d in [a,b]:
 print(median(float(s) for s,w in d.values()))
 for pair in [(0,1),(0,2),(1,2)]:
  print(pair,[[sum(k[:2]==pair and k[4]==lv and win==w for k,(s,win) in d.items()) for w in ['0','1','-1']] for lv in [0,1]])
