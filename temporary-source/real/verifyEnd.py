from pathlib import Path
import re
end=337
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
base=None
for n in (334,336,337):
 names='t0.0 t0.45 t1.85 t2.5 t4.8 loss0.62 loss1.65 loss5.0 ending'.split()
 inspect('outcomes',n,names)
 results=[l for l in Path(f'outcomes{n}.log').read_text().splitlines() if l.startswith('RESULT ')]
 assert len(results)==3 and (base==None or results==base)
 base=results
for n,a,b in [(336,334,336),(337,337,334)]:
 compare('outcomes','courtAB',n,a,b,['t1.85','t4.8','loss1.65','loss5.0','ending'])
 names=[l.split()[-1] for l in Path(f'inclineWinners{n}.log').read_text().splitlines() if l.startswith('MODEL ')]
 assert len(set(names))==14
 inspect('inclineWinners',n,names)
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[336,337]'))

for name in ['archer','soldier','cavalry','scout']:
 assert Path('final337/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [334,336,337]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(334)').replace('[304,end]','[334,end]'))

assert Path('final337/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
