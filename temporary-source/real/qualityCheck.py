from pathlib import Path
import re
s=Path('verifyRidge.py').read_text()
exec(s[s.index('def inspect'):s.index('from ridgePages')])
inspect('brookQuality',334,['quality'+str(i) for i in range(4)])
lines=Path('brookQuality334.log').read_text().splitlines()
assert [l for l in lines if l.startswith('QUALITY')]==[f'QUALITY {i} daylight {str(i>0).lower()} steps {steps}' for i,steps in enumerate([0,9,17,26])]
assert len(set(l for l in lines if l.startswith('VIEW ')))==1
for n in [328,330,331,332,333,334]:
 assert [l for l in Path(f'brook{n}.log').read_text().splitlines() if l.startswith('VIEW ')]==[l for l in Path('brook328.log').read_text().splitlines() if l.startswith('VIEW ')]
print('All six sets match the baseline transforms')
