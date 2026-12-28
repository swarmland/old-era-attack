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

 base=evidence(223)
 for trial in [224,225,226,227,228,230]:
  assert base==evidence(trial),(prefix,trial)
  assert base.count('MARCH true')==3 if prefix=='ash' else sum(l.startswith('MARK ') for l in base)==9
  print(prefix,trial,'matching simulation inputs and times, nine pairs')
for trial in [224,225,226,227,228,230]:
 for tag,rev in [('A',trial if trial%2 else 223),('B',223 if trial%2 else trial)]:
  for key,f,k in [('first','coal','firstsettle'),('hero','coal','herosettle'),('army','coal','armysettle'),('close','coal','firsthit'),('field','ash','armysettle'),('road','pass','after')]:
   for label in 'ab':
    assert Path(f'cinder{trial}{label}',tag+key+'.png').read_bytes()==Path(f+str(rev),k+'.png').read_bytes()
    assert Path(f'cinder{trial}{label}.md').stat().st_size>300
  print('six pairs checked for both reviewers',tag)
logs=[l for l in Path('final230').glob('*.log') if '-engine' not in l.name]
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

for n in [223,224,225,226,227,228,230]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')
def lifetime(n):
 assert len(events('coalLife',n))==10
 lines=Path(f'coalLife{n}.log').read_text().splitlines()
 return [l for l in lines if l.startswith('LIFE ')]
old=lifetime(223)
assert old==lifetime(228) and len(old)==8
for view in ['first','army']:
 for t in [2,7,16,25]:
  l=next(l for l in old if l.startswith(f'LIFE {view} {t} '))
  assert l.split()[3:5]==(['0','0'] if t==25 else ['1','1'])
  assert (float(l.split()[-1])>0)==(t==2)
 for phase in ['hot','cooling','cold']:
  for tag,n in [('A',223),('B',228)]:
   name=view+phase+'.png'
   for reviewer in 'ab':
    assert Path('lifeAB228'+reviewer,tag+name).read_bytes()==Path(f'coalLife{n}',name).read_bytes()
    assert Path('lifeAB228'+reviewer+'.md').stat().st_size>300
print('Recovery matched, 2 views, all five times and both sets of reviews')

revised=lifetime(229)
assert len(revised)==8
for line in old:
 expected=line.replace('(1.0,','(0.0,') if ' 16 ' in line else line
 assert expected in revised,(expected,revised)
for view in ['first','army']:
 for phase in ['hot','cooling','cold']:
  for tag,n in [('A',229),('B',228)]:
   name=view+phase+'.png'
   for reviewer in 'ab':
    assert Path('lifeAB229'+reviewer,tag+name).read_bytes()==Path(f'coalLife{n}',name).read_bytes()
    assert Path('lifeAB229'+reviewer+'.md').stat().st_size>300
print('Round 229 closes both cuts during recovery. Both reviews matched the test frames.')
