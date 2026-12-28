from pathlib import Path
import re
end=362
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
for prefix,job,base,phases,rounds in [('incline','shadeAB',350,['crest','bank','march'],[352,353,355,358,362]),('parry','wardAB',355,['approach','guard'],[358,359,360,362])]:
 names=[view+p for view in ['first','hero','army'] for p in phases]
 def events(n):
  return [l for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith(('MARCH ','PAIR '))]
 inspect(prefix,base,names)
 assert len(events(base))>=3
 for trial in rounds:
  inspect(prefix,trial,names)
  assert events(base)==events(trial)
  a,b=(trial,base) if trial in [353,358,360] else (base,trial)
  compare(prefix,job,trial,a,b,[k for k in names if not k.endswith("bank")])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[352,353,355,358,359,360,362]'))

for name in ['archer','soldier','cavalry','scout']:
 assert Path('final362/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [350,352,353,355,358,359,360,362]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(350)').replace('[304,end]','[350,end]'))

assert Path('final362/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
for n in [355,358,359,360,362]:
 entries=[l for l in Path(f'parry{n}.log').read_text().splitlines() if l.startswith('INSIDE ')]
 assert len(entries)==6
 print(n,'WebGL shield contacts',entries.count('INSIDE true'),'/ 6')
 if n==362: assert entries==['INSIDE true']*6
for n in [355,356,357,358,359,360,362]:
 entries=[l.split() for l in Path(f'aim{n}.log').read_text().splitlines() if l.startswith('DUEL ')]
 assert len(entries)==(72 if n>=359 else 24)
 inside=sum(l[-1]=='true' for l in entries)
 maximum=max(float(l[3]) for l in entries)
 print(n,'Native shield contacts',inside,'/',len(entries),'maximum distance',maximum)
 if n==362: assert inside==72 and maximum<.02
assert Path('final362/motion.log').read_text().count('PASS Spark releases from the animated shield boss')==6
assert Path('final350/daylight.gdshader').read_bytes()==Path('final362/daylight.gdshader').read_bytes()
print('Six shield sparks on target. Full-screen lighting trial reverted.')
def clearance(n):
 rows=[l.split() for l in Path(f'stonegap{n}.log').read_text().splitlines()]
 nearest=min(float(l[4]) for l in rows if l and l[0]=='ROCK')
 axis=[float(l[4]) for l in rows if l and l[0]=='AXIS']
 hero=[float(l[4]) for l in rows if l and l[0]=='SPACE']
 assert len(axis)==1656 and len(hero)==144
 print(n,'minimum distances from rock, other units and hero',nearest,min(axis),min(hero))
 return nearest,min(axis),min(hero)
old=clearance(360)
new=clearance(362)
assert new[0]>.25 and new[1]>=old[1] and new[2]>=old[2]
for fps in [30,60,120]:
 log=Path('fps362.log').read_text()
 assert 'ERROR: ' not in log.replace('ERROR: Condition "ret != noErr"', 'macOS')
 rows=[l.split() for l in log.splitlines() if l.startswith(f'DUEL {fps} ')]
 assert len(rows)==12 and all(row[-1]=='true' for row in rows)
 print(fps,'Hz maximum gap',max(float(row[4]) for row in rows))
