import sys,re
from pathlib import Path
end=int(sys.argv[1])
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s and 'Shader compilation failed' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','MARCH '))]
assert len(events('incline',269))==12 and events('incline',269)==events('incline',270)
for trial in [270,*range(272,276)]:
 name='slopeAB' if trial==270 else 'woodAB'
 source='incline' if trial==270 else 'grade'
 keys='firstcrest herocrest armycrest herobank firstmarch heromarch' if trial==270 else 'firstlane firstwood herolane herowood armylane armywood'
 assert events(source,trial)==events(source,269) and len(events(source,trial))>=6
 for tag,rev in [('A',trial if trial%2 else 269),('B',269 if trial%2 else trial)]:
  for key in keys.split():
   for label in 'ab':
    assert Path(f'{name}{trial}{label}',tag+key+'.png').read_bytes()==Path(f'{source}{rev}',key+'.png').read_bytes()
    assert Path(f'{name}{trial}{label}.md').stat().st_size>300
  print(trial,tag,'six matched frames in both sets')
assert events('slabs',274)==events('slabs',276) and len(events('slabs',276))==6
for side,rev in [('A',274),('B',276)]:
 for f in Path(f'slabs{rev}').glob('*.png'):
  for label in 'ab':
   assert f.read_bytes()==Path('slabAB276'+label,side+f.name).read_bytes()
   assert Path('slabAB276'+label+'.md').stat().st_size>300
 print(rev,'six matched paving captures')
assert events('slabs','Old277')==events('slabs',277) and len(events('slabs',277))==6
for side,rev in [('A',277),('B','Old277')]:
 for f in Path(f'slabs{rev}').glob('*.png'):
  for label in 'ab':
   assert f.read_bytes()==Path('slabAB277'+label,side+f.name).read_bytes()
   assert Path('slabAB277'+label+'.md').stat().st_size>300
 print(rev,'six matched paving captures')
for n in [274,275,276,277]:
 assert len(events('pass',n))==8
 for label in 'ab':
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{label}',f.name).read_bytes()
  assert Path(f'p{n}{label}.md').stat().st_size>300
 print(n,'8 broad frames verified')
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
for role in [1,0,3]:
 r=Path(f'hillstride{end}.log').read_text()
 for phase in ['rise','stand','expire']:
  assert f'ROLE {role} {phase} contacts [0, 0]' in r
 assert re.search(rf'ROLE {role} march contacts \[[1-9]\d*, [1-9]\d*\]',r)
print('Three camera roles verified for rise, rest, march and collapse')
for trial in [269,270,end]:
 points=[float(l.split()[3])*1000 for l in Path(f'ridgegap{trial}.log').read_text().splitlines() if l.startswith('SOLE ')]
 assert len(points)==144 and max(map(abs,points))<50
 print(trial,'mm, mean absolute gap, maximum and minimum',sum(map(abs,points))/144,max(points),min(points))
