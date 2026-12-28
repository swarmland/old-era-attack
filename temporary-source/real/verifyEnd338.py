from pathlib import Path
import re
end=338
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
base=None
for n in (334,336,337,338):
 names='t0.0 t0.45 t1.85 t2.5 t4.8 loss0.62 loss1.65 loss5.0 ending'.split()
 inspect('outcomes',n,names)
 results=[l for l in Path(f'outcomes{n}.log').read_text().splitlines() if l.startswith('RESULT ')]
 assert len(results)==3 and (base==None or results==base)
 base=results
for n,a,b in [(336,334,336),(337,337,334),(338,334,338)]:
 compare('outcomes','courtAB',n,a,b,['t1.85','t4.8','loss1.65','loss5.0','ending'])
 names=[l.split()[-1] for l in Path(f'inclineWinners{n}.log').read_text().splitlines() if l.startswith('MODEL ')]
 assert len(set(names))==14
 inspect('inclineWinners',n,names)
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[336,337,338]'))

for name in ['archer','soldier','cavalry','scout']:
 assert Path('final338/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [334,336,337,338]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(334)').replace('[304,end]','[334,end]'))

assert Path('final338/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
for f in Path('final339').glob('*.gd*'):
 assert f.read_bytes()==(Path('../..')/f.name).read_bytes(),f
logs=[l for l in Path('final339').glob('*.log') if '-engine' not in l.name]
assert len(logs)==25
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
assert total==3623
print(total,'checks in 25 suites after audio update')
for family in ['clop','hoof','wade']:
 for i in range(3):
  file=Path(f'{family}{i}.ogg')
  assert (Path('foley339')/file).read_bytes()==(Path('../../sfx')/file).read_bytes()!=(Path('foley338')/file).read_bytes()
assert contacts(338)==contacts(339)
print('9 new samples confirmed, march counts unchanged')
