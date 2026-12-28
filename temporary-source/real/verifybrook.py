import sys,re
from pathlib import Path
end=int(sys.argv[1])
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s and 'Shader compilation failed' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','VIEW '))]
for n in [236]+list(range(238,end+1)):
 assert len(events('brook',n))==18 and events('brook',n)==events('brook',236)
 assert len(events('pass',n))==8
 assert len(list(Path(f'brook{n}').glob('*.png')))==9
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 for label in 'ab':
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{label}',f.name).read_bytes()
  assert Path(f'p{n}{label}.md').stat().st_size>300
 print(n,'all nine camera transforms matched, eight broad scenes verified for both reviewers')
for trial in range(238,end+1):
 name='brookAB' if trial==238 else 'fordAB'
 for tag,rev in [('A',trial if trial%2 else 236),('B',236 if trial%2 else trial)]:
  for key in ['firstbend','herobend','armybend','firstpool','heropool' if trial==238 else 'firstford','armyford']:
   for label in 'ab':
    assert Path(f'{name}{trial}{label}',tag+key+'.png').read_bytes()==Path(f'brook{rev}',key+'.png').read_bytes()
    assert Path(f'{name}{trial}{label}.md').stat().st_size>300
  print(trial,tag,'six water scenes matched both review inputs')
logs=[l for l in Path(f'final{end}').glob('*.log') if '-engine' not in l.name]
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
