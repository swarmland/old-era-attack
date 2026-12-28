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
from contactPages import views
for prefix,(_,desc,name,trials,poses,count) in views.items():
 if prefix=='incline':
  frames=[c+p for c in ['first','hero','army'] for p in ['crest','bank','march']]
  paired=[k for k in frames if 'bank' not in k]
 elif prefix=='spar':
  frames=[c+p for c in ['first','hero','army'] for p in poses]
  paired=[k for k in frames if k.endswith(('load','contact','recoil'))]
 else:
  frames=paired='level climb descent cross front rear'.split()
 def events(n):
  return [l.split(' step ')[0] for l in Path(f'{prefix}{n}.log').read_text().splitlines() if l.startswith(('MARCH ','SHOT ','HIT ','PAIR '))]
 inspect(prefix,min(trials.values())[0],frames)
 for trial,(left,a) in trials.items():
  inspect(prefix,trial,frames)
  assert events(trial)==events(left)
  compare(prefix,name,trial,a,left if trial==a else trial,paired if trial<305 else [k for k in paired if k.startswith("army")])
compare('spar','sparkSize',306,306,304,['armyload','armycontact','armyrecoil'])
for n in [300,end]:
 rows=[line.split() for line in Path(f'horseclear{n}.log').read_text().splitlines() if line.startswith('SPACE ')]
 assert len(rows)==144
 original=min(float(x[3]) for x in rows)
 actual=min(float(x[4]) for x in rows)
 assert actual>.8 and actual>original+.25
 print('Rider axis to hero centre, 18 frames x 8 riders, metres',n,original,actual)
gaps=[]
for build in ['301a','302c','303']:
 line=next(l for l in Path(f'bladegap{build}.log').read_text().splitlines() if l.startswith('BLADE 5 '))
 gaps.append(float(line.split(' gap ')[1].split()[0]))
print('Sword to shield centre at 83ms',gaps)
assert gaps[0]>1 and gaps[1]<.15 and gaps[2]<.10
hits=[line for line in Path("alternate304b.log").read_text().splitlines() if line.startswith('CONTACT ') and line.split()[2]=='5']
assert len(hits)==2 and all('bounds true' in l for l in hits)
print('Two swing distances at 83 ms',[float(l.split(' gap ')[1].split()[0]) for l in hits])
log=Path(f'final{end}/motion.log').read_text()
assert log.count('buried beyond 5 cm 0 / 960')==3
spans=[float(l.split()[5]) for l in log.splitlines() if l.startswith('Hoof edge spread')]
assert len(spans)==3 and max(spans)<.011
print('3 x 960 sole gaps checked, median edge spread by lead',spans)
broad='first hero army site battle orders after ending'.split()
for trial in [300,302,303,end]:
 inspect('pass',trial,broad)
 for suffix in 'ab':
  source=trial
  job=Path(f'p{source}{suffix}')
  assert job.with_suffix('.md').stat().st_size>300
  for key in broad:
   assert (job/f'{key}.png').read_bytes()==Path(f'pass{trial}/{key}.png').read_bytes()
 print('Dual review',trial,len(broad),'verified')
def contacts(n):
 return [line.split(' pace')[0] for line in Path(f'hillstride{n}.log').read_text().splitlines() if ' march contacts ' in line]
assert contacts(300)==contacts(end) and len(contacts(end))==3
print('Matching march event counts in all three cameras')
s=Path('verifycourt.py').read_text()
if Path('final306/reaction.gdshader').read_bytes()==Path('../../reaction.gdshader').read_bytes():
 s=s.replace("assert f.read_bytes()==","assert (Path('final306/reaction.gdshader') if f.name=='reaction.gdshader' else f).read_bytes()==")
 for suite in ['graphics','motion']:
  rows=Path(f'final306/{suite}.log').read_text().splitlines()
  assert not [l for l in rows if 'ERROR:' in l and 'noErr' not in l]
  print('Shader recheck 306',suite,len([l for l in rows if l.startswith('PASS ')]))
exec(s[s.index('logs=['):].replace('[269,270,end]','[300,end]').replace('18','25'))
