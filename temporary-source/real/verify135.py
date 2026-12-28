from pathlib import Path
for n in [130,131,134]:
 source=Path('verify130.py').read_text().replace('130',str(n))
 if n==131: source=source.replace("(129,'B'),(131,'A')","(129,'A'),(131,'B')")
 exec(source)
def summary(n):
 lines=Path(f'crossview{n}.log').read_text().splitlines()
 assert not any('SCRIPT ERROR' in l or 'SHADER ERROR' in l for l in lines)
 return [l for l in lines if l.startswith(('TIME ','MARCH ','FX ','GOAL ','PRINTS '))]
assert summary(135)==summary(134)[-16:]
for tag,n in [('A',134),('B',135)]:
 for k in ['windup','reaction','fall','clash']:
  p='army'+k+'.png'
  for review in ['orderpair135','ordersreview135a','ordersreview135b']:
   assert Path(f'crossview{n}/{p}').read_bytes()==Path(review,tag+p).read_bytes()
print('Orders trial matches all four simulation checkpoints and both reviews.')
logs=[l for l in Path('final135').glob('*.log') if '-engine' not in l.name]
assert len(logs)==17
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks across 17 suites')
c=Path('contacts135.log').read_text()
assert c.count('mid-stagger steps 0 resumed [3, 3]')==3 and c.count('infantry and mounted [4, 4]')==3
print('All three roles have matching footfall interruption and recovery counts.')
for l in Path('final135/motion.log').read_text().splitlines():
 if 'fall min joint' in l: print(l)
for src in ['fallcheck130','fallcheck131','fallcheck134','ordersreview135']:
 for suffix in ['a','b']:
  f=Path(src+suffix+'.md')
  assert f.stat().st_size>300,f
print('Eight review responses present.')
