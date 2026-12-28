from pathlib import Path
import re
end=350
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
for prefix,job,base,phases,rounds in [('bastion','keepAB',347,['yard','wall'],[348,350]),('bastion','keepAB',348,['yard','wall'],[349])]:
 names=[view+p for view in ['first','hero','army'] for p in phases]
 def events(n):
  return [l for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith('VIEW ')]
 inspect(prefix,base,names)
 assert len(events(base))>=3
 for trial in rounds:
  inspect(prefix,trial,names)
  assert events(base)==events(trial)
  a,b=(trial,base) if trial in [349,350] else (base,trial)
  compare(prefix,job,trial,a,b,names)
exec(s[s.index('log=Path(f\'final'):s.index('def contacts')].replace('range(309,end+1)','[348,349,350]'))

for name in ['archer','soldier','cavalry','scout']:
 assert Path('final350/'+name+'.lod').read_bytes()==Path('../../art/champions/'+name+'.lod').read_bytes()
print('All four reduced meshes match the tested files')
for n in [346,348,349,350]:
 data=Path(f'pass{n}.log').read_text()
 assert 'DEBRIS 1 CONTACTS 6 DAMAGE [3, 3, 3, 2, 2, 2]' in data
 print('Staged strike has 6 contacts and one debris batch',n)
exec(s[s.index('def contacts'):].replace('contacts(304)','contacts(346)').replace('[304,end]','[346,end]'))

assert Path('final350/ledge.png').read_bytes()==Path('../../art/surfaces/ledge.png').read_bytes()
inspect('bastionlow',end,names)
assert Path('bastionlow350.log').read_text().count('LEVEL 0')==6
print('Six opposing castle views at lowest quality')
