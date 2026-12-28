from pathlib import Path
import re
end=324
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
base=None
for n in (321,322,323,324):
 names=[c+phase for c in ['first','hero','army'] for phase in ['hit','smoke','scar']]
 inspect('strike',n,names)
 data=Path(f'strike{n}.log').read_text()
 events=[l for l in data.splitlines() if l.startswith(('TIME ','FX ','caster '))]
 if base: assert events==base
 else: base=events
 assert len([l for l in events if l.startswith('TIME ')])==9 and len([l for l in events if 'marks 1' in l])==9
 print('All three cameras, same spell timing, hit points and scar count',n)
for n,a,b in [(322,321,322),(323,323,321),(324,321,324)]:
 compare('strike','burnAB',n,a,b,[c+p for c in ['first','hero','army'] for p in ['hit','scar']])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[322,323,end]'))
for name in ['archer','soldier','cavalry','scout']:
 assert Path('final324/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [321,322,323,324]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(321)').replace('[304,end]','[321,end]'))
