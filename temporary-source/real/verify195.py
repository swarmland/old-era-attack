from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(188,188,186),(189,188,189),(190,186,190),(191,191,190),(192,191,192),(193,193,192),(195,192,195)]:
 for tag,r in [('A',a),('B',b)]:
  assert len(events("grade",r))==6
  for v in ['first','hero','army']:
   for k in ['crest','bank']:
    src=Path("grade"+str(r),v+k+'.png')
    for dest in ['gpair'+str(n),'gcheck'+str(n)+'a','gcheck'+str(n)+'b']:
     assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'gcheck{n}{label}.md').stat().st_size>300
 print('Terrain',n,'verified A',a,'B',b)
grid=Path("footgrid192.log").read_text()
assert 'OUTLIER' not in grid and grid.count('buried beyond 5 cm 0 / 5184')==3
print('15552 skinned hoof measurements within five centimetres')
logs=[l for l in Path('final196').glob('*.log') if '-engine' not in l.name]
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

for n in [186,194,195]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')

