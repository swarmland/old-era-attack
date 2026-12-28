from pathlib import Path
import sys,re,ast
from horseviews import views
end=284
def events(prefix,n):
 data=Path(f'{prefix}{n}.log').read_text()
 assert not re.search('SCRIPT ERROR|SHADER ERROR|Shader compilation failed|Too many', data)
 return [l for l in data.splitlines() if l.startswith(('SHOT ','POSE ','MARCH '))]
for prefix,(title,desc,label,trials,poses,count) in views.items():
 for n,(left,a) in trials.items():
  b=n if a==left else left
  assert events(prefix,left)==events(prefix,n)
  for tag,rev in [('A',a),('B',b)]:
   files=list(Path(prefix+str(rev)).glob('*.png'))
   assert len(files)==count
   for suffix in 'ab':
    target=f'{label}{n}{suffix}'
    assert Path(target+'.md').stat().st_size>300
    copies=list(Path(target).glob(tag+'*.png'))
    assert len(copies)==6
    for copy in copies:
     assert copy.read_bytes()==Path(prefix+str(rev),copy.name[1:]).read_bytes()
  print(title,n,'two sets of six matched pairs')
for n in (281,282,283,284):
 assert len(events('pass',n))==8
 for suffix in 'ab':
  assert Path(f'p{n}{suffix}.md').stat().st_size>300
  for f in Path('pass'+str(n)).glob('*.png'):
   assert Path(f'p{n}{suffix}',f.name).read_bytes()==f.read_bytes()
 print(n,'eight scenes verified for both reviewers')
for rev in (279,280,282,283,284):
 vals=Path(f'expiry{rev}.log').read_text()
 for role in [1,0,3]:
  for stage in ['rise','expire']:
   line=next(l for l in vals.splitlines() if l.startswith(f'DELTA {role} {stage} 0 '))
   assert line.endswith('[8, 8]')
   err=ast.literal_eval(line[line.index('['):line.index(']')+1])
   if rev>279: assert err[1]<.001 and err[0]<(.075 if stage=='rise' else .001)
   if role==1: print(rev,stage,err)
for n in (280,281,282,283,284):
 vals=Path(f'guard{n}.log').read_text().splitlines()
 steps=[ast.literal_eval(l[l.index('['):l.index(']')+1]) for l in vals if l.startswith('HANDS ') and l.split()[2]=='2']
 assert len(steps)==3
 if n>280: assert all(max(s)<.0001 for s in steps)
 print(n,'peak jump at cue',max(map(max,steps)))
s=Path('verifycourt.py').read_text()
exec(s[s.index('logs=['):].replace('[269,270,end]','[277,282,end]'))
