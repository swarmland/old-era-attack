from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','MARCH '))]
for n in [230,232,235,236]:
 assert len(events('incline',n))==12 and events('incline',n)==events('incline',230)
 assert len(events('pass',n))==8
 for label in 'ab':
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{label}',f.name).read_bytes()
  assert Path(f'p{n}{label}.md').stat().st_size>300
 print(n,'matched nine slope frames, three destinations and eight broad images')
for trial in [232,235,236]:
 for tag,rev in [('A',230 if trial!=235 else trial),('B',trial if trial!=235 else 230)]:
  for key in ['firstcrest','herocrest','armycrest','herobank','firstmarch','heromarch']:
   for label in 'ab':
    assert Path(f'slopeAB{trial}{label}',tag+key+'.png').read_bytes()==Path(f'incline{rev}',key+'.png').read_bytes()
    assert Path(f'slopeAB{trial}{label}.md').stat().st_size>300
  print('six paired frames verified for both reviewers',trial,tag)
logs=[l for l in Path('final236').glob('*.log') if '-engine' not in l.name]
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
s=Path('spacing236.log').read_text()
assert s.count('true true')==3 and len(re.findall('^PICK .* true$',s,re.M))==2
print('All three camera position and range checks, both selection checks passed')
for n in [232,236]:
 assert len(re.findall('^POSE ',Path(f'approach{n}.log').read_text(),re.M))==220
print('Both 220-frame route logs complete')
