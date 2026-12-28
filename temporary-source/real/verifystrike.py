import sys,re
from pathlib import Path
end=int(sys.argv[1])
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s and 'Shader compilation failed' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','TIME ','FX '))]
for n in range(258,end+1):
 events_now=events('strike',n)
 assert len(events_now)==45
 for i in range(15):
  t,fx,shot=events_now[i*3:i*3+3]
  assert abs(float(t.split()[1])-[.45,.7,.95,1.85,3.8][i%5])<.001
  assert fx.endswith('marks '+str(int(i%5>0)))
  if i%5: assert 'horse 0.0 soldier 0.0' in t
  assert shot==events('strike',258)[i*3+2]
 assert len(events('pass',n))==8
 assert len(list(Path(f'strike{n}').glob('*.png')))==15
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 for label in 'ab':
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{label}',f.name).read_bytes()
  assert Path(f'p{n}{label}.md').stat().st_size>300
 print(n,'all 15 shots, damage, time and burn counts matched, eight broad scenes verified for both reviewers')
for trial in range(259,end+1):
 name='strikeAB'
 for tag,rev in [('A',trial if trial%2==0 else 258),('B',258 if trial%2==0 else trial)]:
  for key in ['firsthit','herohit','armyhit','firstscar','heroscar','armyscar']:
   for label in 'ab':
    assert Path(f'{name}{trial}{label}',tag+key+'.png').read_bytes()==Path(f'strike{rev}',key+'.png').read_bytes()
    assert Path(f'{name}{trial}{label}.md').stat().st_size>300
  print(trial,tag,'six strike scenes matched both review inputs')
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
for f in Path(f'final{end}').glob('*.gd*'):
 assert f.read_bytes()==(Path('../..')/f.name).read_bytes(),f
for n in range(1,4):
 r=Path(f'contacts142{end}.log').read_text()
 for time,count in [(.035,2),(.105,2),(.63,0)]:
  assert re.search(f'role {n} elapsed {time} .* instances {count}',r)
 assert f'role {n} max buckle 1.0 mid-stagger steps 0 resumed [3, 4]' in r
print('Five file versions checked and three roles recovered from stagger')
