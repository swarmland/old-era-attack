from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(220,219,220),(221,221,219),(222,219,222),(223,223,219)]:
 name='gradeLeaf' if n==220 else 'gradeGrove'
 for tag,r in [('A',a),('B',b)]:
  assert len(events(name,r))==6
  for v in ['first','hero','army']:
   for k in ['wood','lane']:
    src=Path(name+str(r),v+k+'.png')
    for dest in ['leafpair'+str(n),'leafAB'+str(n)+'a','leafAB'+str(n)+'b']:
     assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'leafAB{n}{label}.md').stat().st_size>300
 print('Trees',n,'verified A',a,'B',b)
logs=[l for l in Path('final223').glob('*.log') if '-engine' not in l.name]
assert len(logs)==18
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks in 18 suites')
urls=re.findall(r'\]\(([^)]+)\)',Path('results.md').read_text())
anchors=['#'+h.lower().replace(' ','-') for h in re.findall(r'^## (.+)$',Path('results.md').read_text(),re.M)]
for url in urls:
 if url.startswith('#'):
  assert url in anchors,url
  continue
 assert Path(url.split("?")[0]).is_file() and Path(url.split("?")[0]).stat().st_size,url
print(len(urls),'links verified')

for n in [218,220,221,222,223]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')


tiers=Path('gradeTiers223.log').read_text().splitlines()
assert len(events('gradeTiers',223))==12
for i in range(4):
 for v in ['first','hero','army']:
  assert f'TIER {v}wood {i} mask {256 if i==0 else 1024}' in tiers
  assert Path(f'gradeTiers223/{v}wood{i}.png').stat().st_size>50000
print('Checked 4 graphics presets in 3 views')
from edgecount import measure
assert len(events('gradeEdges',223))==4
assert [measure(f'gradeEdges223/{f}.png') for f in ['original2','revised2','original0','revised0']]==[24,3,3,3]
