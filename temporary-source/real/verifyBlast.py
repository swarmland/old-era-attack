from pathlib import Path
import sys,re
end=int(sys.argv[1])
def inspect(prefix,n,names):
 data=Path(f'{prefix}{n}.log').read_text()
 assert not re.search('SCRIPT ERROR|SHADER ERROR|Shader compilation failed|Too many', data)
 assert [l[5:] for l in data.splitlines() if l.startswith('SHOT ')]==names
 assert sorted(p.stem for p in Path(f'{prefix}{n}').glob('*.png'))==sorted(names)
 print(prefix,n,len(names),'headless frames')
def compare(prefix,name,n,a,b,names):
 for suffix in 'ab':
  job=Path(f'{name}{n}{suffix}')
  assert job.with_suffix('.md').stat().st_size>300
  for key in names:
   for letter,src in [('A',a),('B',b)]:
    assert (job/f'{letter}{key}.png').read_bytes()==Path(f'{prefix}{src}/{key}.png').read_bytes()
 print(name,n,len(names),'matched A/B pairs per reviewer')
from blastPages import views
for prefix,(_,desc,name,trials,poses,count) in views.items():
 order=['burst','hot','cold'] if prefix=='pavingHit' else ['before','hit','fall','smoke','scar']
 cameras=['first','hero','army']
 frames=[c+p for c in cameras for p in order]
 paired=[c+p for c in cameras for p in (['hot','cold'] if prefix=='pavingHit' else ['smoke','scar'])]
 def events(n):
  return [l for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith(('TIME ','SHOT ','FX ','caster '))]
 inspect(prefix,290,frames)
 for trial,(left,a) in trials.items():
  inspect(prefix,trial,frames)
  assert events(trial)==events(left)
  compare(prefix,name,trial,a,left if trial==a else trial,paired)
for n in (293,294,end):
 inspect('life',n,'clean impact cool recovery expired frost'.split())
 lines=[l.split() for l in Path(f'life{n}.log').read_text().splitlines() if l.startswith('AGE ')]
 assert [tuple(map(int,l[3:5])) for l in lines]==[(0,0),(1,1),(1,1),(1,1),(0,0),(1,0)]
 assert [float(l[5][1:-1]) for l in lines]==[0.,1.,1.,0.,0.,0.]
 print(n,'fire recovered, frost has no fire debris')
broad='first hero army site battle orders after ending'.split()
for trial in [290,294,end]:
 inspect('pass',trial,broad)
 for suffix in 'ab':
  job=Path(f'p{trial}{suffix}')
  assert job.with_suffix('.md').stat().st_size>300
  for key in broad:
   assert (job/f'{key}.png').read_bytes()==Path(f'pass{trial}/{key}.png').read_bytes()
 print('Dual review',trial,len(broad),'verified')
s=Path('verifycourt.py').read_text()
exec(s[s.index('logs=['):].replace('[269,270,end]','[290,end]'))
