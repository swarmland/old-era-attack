from pathlib import Path
import re
end=329
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
base=None
for n in (324,325,326,328,329):
 names=[c+phase for c in ['first','hero','army'] for phase in ['crest','bank','march']]
 inspect('incline',n,names)
 data=Path(f'incline{n}.log').read_text()
 events=[l for l in data.splitlines() if l.startswith(('SHOT ','MARCH '))]
 if base: assert events==base
 else: base=events
 assert len([l for l in events if l.startswith('SHOT ')])==9 and len([l for l in events if l.startswith('MARCH ')])==3
 print('All three cameras, same march positions and clock',n)
for n,a,b in [(325,324,325),(326,326,324),(328,324,328),(329,329,324)]:
 compare('incline','rockAB',n,a,b,[c+p for c in ['first','hero','army'] for p in ['crest','bank']])
compare('incline','edgeAB',329,328,329,[c+p for c in ['first','hero','army'] for p in ['crest','bank']])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[325,326,328,end]'))
for name in ['archer','soldier','cavalry','scout']:
 assert Path('final329/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [324,325,326,328,329]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(324)').replace('[304,end]','[324,end]'))

assert Path('final329/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
