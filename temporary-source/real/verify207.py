from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]

for prefix in ['coal','ash']:
 def evidence(n):
  lines=Path(f'{prefix}{n}.log').read_text().splitlines()
  assert len(events(prefix,n))==9
  assert all(Path(f'{prefix}{n}',v+t+'.png').stat().st_size>50000 for v in ['first','hero','army'] for t in ['hit','settle','late'])
  return [l for l in lines if l.startswith(('MARCH ','TIME ','FX ','MARK ','SHOT '))]
 base=evidence(202)
 assert base==evidence(207)
 assert base.count('MARCH true')==3 if prefix=='ash' else sum(l.startswith('MARK ') for l in base)==9
 print(prefix,'matching simulation inputs and times, nine pairs')
for tag,rev in [('A',207),('B',202)]:
 for key,f,k in [('first','coal','firstsettle'),('hero','coal','herosettle'),('army','coal','armysettle'),('close','coal','firsthit'),('field','ash','armysettle'),('road','pass','after')]:
  for label in 'ab':
   assert Path(f'cinder207{label}',tag+key+'.png').read_bytes()==Path(f+str(rev),k+'.png').read_bytes()
   assert Path(f'cinder207{label}.md').stat().st_size>300
 print('six pairs checked for both reviewers',tag)
logs=[l for l in Path('final207').glob('*.log') if '-engine' not in l.name]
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

for n in [202,203,206,207]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')

