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
yard='first hero army'.split()
for trial in (284,285,286,287,288,289,end): inspect('yard',trial,yard)
for trial in (287,289,end):
 compare('yard','yardAB',trial,trial if trial==287 else 284,284 if trial==287 else trial,yard)
broad='first hero army site battle orders after ending'.split()
for trial in (284,285,289,end): inspect('pass',trial,broad)
compare('pass','shadeAB',285,284,285,broad[:6])
for trial in [289,end]:
 for suffix in 'ab':
  job=Path(f'p{trial}{suffix}')
  assert job.with_suffix('.md').stat().st_size>300
  for key in broad:
   assert (job/f'{key}.png').read_bytes()==Path(f'pass{trial}/{key}.png').read_bytes()
 print('Dual review',trial,len(broad),'verified')
s=Path('verifycourt.py').read_text()
exec(s[s.index('logs=['):].replace('[269,270,end]','[284,end]'))
