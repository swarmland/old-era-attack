from pathlib import Path
import re
def data(file):
 rows={}
 for line in Path(file).read_text().splitlines():
  if ' triangles ' not in line: continue
  key,_,count,_,area,_,_,p95,_,p99,_,aspect=line.split()
  rows[key]=int(count),float(area),float(p95),float(p99),float(aspect)
 assert len(rows)==4
 return rows
a=data('original_twigs219.log')
print('Trial | Triangles | Area m² | Area change | Worst aspect')
for i in [219,220,221,222]:
 b=a if i==219 else data(f'twigs{i}.log')
 assert all(a[k][0]==b[k][0] for k in a)
 area=sum(v[1] for v in b.values())
 change=100*(area/sum(v[1] for v in a.values())-1)
 aspect=max(v[-1] for v in b.values())
 print(f'{i} | {sum(v[0] for v in b.values())} | {area:.1f} | {change:+.1f}% | {aspect:.2f}')
 if i==222:
  assert aspect<6 and abs(change)<3
  for k in a:
   assert b[k][2]<a[k][2]*.5 and b[k][3]<a[k][3]*.5
