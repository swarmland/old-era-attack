from pathlib import Path
import math,itertools,ast
for n in range(101,107):
 folder=Path('ranks'+str(n))
 lines=folder.with_suffix('.log').read_text().splitlines()
 assert len(list(folder.glob('*.png')))==9 and sum(l.startswith('SHOT ') for l in lines)==9
 assert not any('SCRIPT ERROR' in l or 'SHADER ERROR' in l for l in lines)
 for t in (20,39,75):
  samples=[l.split(' ',2)[2] for l in lines if l.startswith('STEP '+str(t)+' ')]
  assert len(samples)==3 and len(set(samples))==1
  units=ast.literal_eval(samples[0])
  gaps=[math.dist(a,b) for a,b in itertools.combinations(units,2)]
  print(n,t,'nearest %.3f'%min(gaps),'under 1.65',sum(d<1.65 for d in gaps),'to mage %.3f'%min(math.dist(p,(35,2.2)) for p in units))
for n,a,b in [(102,101,102),(103,103,102),(104,104,101),(105,104,105),(106,106,104)]:
 for tag,rev in [('A',a),('B',b)]:
  for pov in ['first','hero','army']:
   img=Path(f'ranks{rev}/{pov}rest.png').read_bytes()
   for reviewer in 'ab':
    assert Path(f'rankcheck{n}{reviewer}/{tag}{pov}.png').read_bytes()==img
print('Verified every blind pair and matched simulation times in three views')
