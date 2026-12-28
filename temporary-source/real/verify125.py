from pathlib import Path
exec(Path('verify106.py').read_text())
for src,ref,n in [('pass125','p125',8),('grades112','gradecheck112',6),('grades118','gradecheck118',6),('grades125','gradecheck125',6),('sitepair110','sitecheck110',6),('sitepair109','sitecheck109',6),('pass109','p109',8),('homes108','homecheck108',6),('flashpair107','flashcheck107',6)]:
 images=list(Path(src).glob('*.png'))
 assert len(images)==n
 for p in images:
  assert p.read_bytes()==(Path(ref+'a')/p.name).read_bytes()==(Path(ref+'b')/p.name).read_bytes()
 print(src,n)
for rev,tag in [(105,'A'),(107,'B')]:
 for pov in ['first','hero','army']:
  assert Path(f'crossview{rev}/{pov}reaction.png').read_bytes()==Path(f'flashpair107/{tag}{pov}.png').read_bytes()
for key in ['MARCH ','TIME ','GOAL ','FX ']:
 a,b=[[s for s in Path(f'crossview{rev}.log').read_text().splitlines() if s.startswith(key)] for rev in (105,107)]
 assert a==b and a,(key,a,b)
print('MARCH, TIME, GOAL and FX lines match')
for n in ('grade111','grade112','grade118','grade125','pass125','homes108','crossview107','pass105','pass109','site109','site110'):
 log=Path(n+'.log').read_text()
 assert 'SHADER ERROR' not in log and 'SCRIPT ERROR' not in log
print('No script or shader errors in headless captures')

for key in ['first','hero','army']:
 for tag,src in [('A','homes108/A'),('B','site109/')]:
  assert Path('sitepair109/'+tag+key+'.png').read_bytes()==Path(src+key+'.png').read_bytes()
s=Path('readback109.log').read_text()
assert s.count('CPU 0.0 texture 0.0')==3 and 'RESTORE 0.00392' in s
logs=[p for p in Path('final126').glob('*.log') if '-engine' not in p.name]
assert len(logs)==17
total=0
for p in logs:
 for line in p.read_text().splitlines():
  assert 'ERROR:' not in line or 'noErr' in line,(p,line)
  total+=line.startswith('PASS ')
print(total,'tests across',len(logs),'suites')

for key in ['first','hero','army']:
 for tag,src in [('A','site109/'),('B','site110/')]:
  assert Path('sitepair110/'+tag+key+'.png').read_bytes()==Path(src+key+'.png').read_bytes()
print('Roof comparison matched both sets of review images')

for rev,a,b in [(112,112,111),(118,111,118),(125,125,118)]:
 for key in ['first','hero','army']:
  for tag,src in [('A',a),('B',b)]:
   assert Path(f'grades{rev}/{tag}{key}.png').read_bytes()==Path(f'grade{src}/{key}.png').read_bytes()
print('Summit pairs match the three original views in each round')
