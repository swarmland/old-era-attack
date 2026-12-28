from pathlib import Path
import re
end=321
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
for prefix,builds in [('incline',[316,317,318]),('column',[316,321])]:
 phases=['crest','bank','march'] if prefix=='incline' else ['crest','bank','turn','march']
 names=[c+p for c in ['first','hero','army'] for p in phases]
 if prefix=='column': names.append('armywide')
 base=None
 for n in builds:
  inspect(prefix,n,names)
  data=Path(f'{prefix}{n}.log').read_text()
  if prefix=='column': assert 'BATCH true' in data
  events=[l for l in data.splitlines() if l.startswith('MARCH ')]
  assert len(events)==3
  if base: assert events==base
  else: base=events
for n,a,b in [(317,316,317),(318,318,316)]:
 compare('incline','scaleAB',n,a,b,[c+p for c in ['first','hero','army'] for p in ['crest','march']])
compare('column','columnAB',321,316,321,'firstcrest herocrest armycrest firstmarch heroturn armywide'.split())
exec(s[s.index('for n in [304,end]'):s.index('bounds=')])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[318,end]'))
for name in ['archer','soldier','cavalry','scout']:
 assert Path('final321/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in (318,319,320,321):
 lines=Path(f'axes{n}.log').read_text().splitlines()
 points=[float(l.split()[4]) for l in lines if l.startswith('AXIS ') and int(l.split()[1])>=0 and int(l.split()[3])<8]
 assert len(points)==504
 print(n,'closest axes',min(points),'m')
 if n==321: assert min(points)>.4
exec(s[s.index("s=Path('verifycourt.py')"):].replace('[304,end]','[316,end]'))
