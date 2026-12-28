from pathlib import Path
import re
end=334
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
base=None
for n in (328,330,331,332,333,334):
 names=[c+phase for c in ['first','hero','army'] for phase in ['bend','ford','pool']]
 inspect('brook',n,names)
 data=Path(f'brook{n}.log').read_text()
 events=[l for l in data.splitlines() if l.startswith(('SHOT ','VIEW '))]
 if base: assert events==base
 else: base=events
 assert len([l for l in events if l.startswith('SHOT ')])==9 and len([l for l in events if l.startswith('VIEW ')])==9
 print('All three cameras, same camera transforms',n)
for n,a,b in [(330,328,330),(331,331,328),(332,328,332),(333,333,328),(334,328,334)]:
 compare('brook','waveAB',n,a,b,[c+p for c in ['first','hero','army'] for p in ['bend','ford','pool']])
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[330,331,332,333,334]'))
compare("brook","shoreAB",333,332,333,names)
for name in ['archer','soldier','cavalry','scout']:
 assert Path('final334/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [328,330,331,332,333,334]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(328)').replace('[304,end]','[328,end]'))

assert Path('final334/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
