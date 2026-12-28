from pathlib import Path
import re
end=346
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
for prefix,job,base,phases,rounds in [('incline','braceAB',339,['crest','bank','march'],[340,341,344,345]),('strike','flameAB',340,['hit','smoke','scar'],[341,344,346])]:
 names=[view+p for view in ['first','hero','army'] for p in phases]
 def events(n):
  return [l for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith(('TIME ','MARCH ','FX ','caster '))]
 inspect(prefix,base,names)
 assert len(events(base))>=3
 for trial in rounds:
  inspect(prefix,trial,names)
  assert events(base)==events(trial)
  a,b=(trial,base) if trial in [341,345,346] else (base,trial)
  compare(prefix,job,trial,a,b,[k for k in names if not k.endswith(phases[1])])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[341,344,345,346]'))

for name in ['archer','soldier','cavalry','scout']:
 assert Path('final346/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [338,341,344,345,346]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(338)').replace('[304,end]','[338,end]'))

assert Path('final346/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
def spacing(n):
 lines=Path(f'clear{n}.log').read_text().splitlines()
 rows=[l.split() for l in lines if l.startswith('AXIS ')]
 assert len(rows)==1656
 horses=[float(row[4]) for row in rows if int(row[3])<8]
 soldiers=[float(row[4]) for row in rows if int(row[3])>=8]
 hero=[float(l.split()[4]) for l in lines if l.startswith('SPACE ')]
 assert len(hero)==144 and min(hero)>.8
 assert len(horses)==504 and len(soldiers)==1152
 return sum(d<.65 for d in horses),min(horses[-28:]),min(soldiers)
start=spacing(341)
finish=spacing(346)
assert finish[0]<start[0] and finish[1]>start[1]+.15 and finish[2]>.85
print('Pairs below .65 m, last frame minimum distance, minimum distance to infantry',start,finish)
for f in ['formation.gd','champion.gd','camera_motion.gd','troop_contact.gdshader','steed.gd','world.gd']:
 assert Path('final345/'+f).read_bytes()==Path('final346/'+f).read_bytes()
print('Formation, pose and camera code match the reviewed march')
assert spacing(345)==spacing(346)
print('Same clearances confirmed after firelight revision')
