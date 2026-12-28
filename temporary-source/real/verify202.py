from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(198,198,195),(201,195,201)]:
 for tag,r in [('A',a),('B',b)]:
  assert len(events("grade",r))==6
  for v in ['first','hero','army']:
   for k in ['crest','bank']:
    src=Path("grade"+str(r),v+k+'.png')
    for dest in ['gpair'+str(n),'gcheck'+str(n)+'a','gcheck'+str(n)+'b']:
     assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'gcheck{n}{label}.md').stat().st_size>300
 print('Terrain',n,'verified A',a,'B',b)
for n,a,b in [(197,197,196),(198,196,198),(199,199,198),(202,199,202)]:
 for tag,r in [('A',a),('B',b)]:
  prefix='boots' if n==197 else 'tread'
  assert len(events(prefix,r))==4
  for view in ['level','climb','descent','cross']:
   src=Path(prefix+str(r),view+'.png')
   for dest in [f'bootpair{n}',f'bootcheck{n}a',f'bootcheck{n}b']:
    assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in 'ab':assert Path(f'bootcheck{n}{label}.md').stat().st_size>300
 print('Boots',n,'verified A',a,'B',b)
def sweep(n):
 return [l for l in Path(f'bootends{n}.log').read_text().splitlines() if l.startswith(('SLOPE','Ends ','OUTLIER'))]
data=sweep(201)
assert data==sweep(199) and len(data)==8
assert sum('2592 boots' in l and min(map(float,l.split()[-3::2]))>=-.05 and max(map(float,l.split()[-3::2]))<=.05 for l in data)==4
print('10368 placements within tolerance')
logs=[l for l in Path('final202').glob('*.log') if '-engine' not in l.name]
assert len(logs)==17
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks in 17 suites')
urls=re.findall(r'\]\(([^)]+)\)',Path('results.md').read_text())
anchors=['#'+h.lower().replace(' ','-') for h in re.findall(r'^## (.+)$',Path('results.md').read_text(),re.M)]
for url in urls:
 if url.startswith('#'):
  assert url in anchors,url
  continue
 assert Path(url.split("?")[0]).is_file() and Path(url.split("?")[0]).stat().st_size,url
print(len(urls),'links verified')

for n in [195,201,202]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')

