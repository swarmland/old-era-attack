from pathlib import Path
def events(n):
 lines=Path(f'crossview{n}.log').read_text().splitlines()
 assert not any('SCRIPT ERROR' in l or 'SHADER ERROR' in l for l in lines)
 lines=[l for l in lines if l.startswith(('TIME ','MARCH ','FX ','GOAL ','PRINTS '))]
 assert len(lines)==16
 return lines
for n,a,b in [(136,136,135),(137,135,137),(138,138,137),(139,138,139),(140,140,139),(141,135,140),(142,135,142)]:
 for tag,r in [('A',a),('B',b)]:
  assert events(r)==events(135)
  for k in ['windup','reaction','fall','clash']:
   p='army'+k+'.png'
   for rev in [f'orderpair{n}',f'ordersreview{n}a',f'ordersreview{n}b']:
    assert Path(f'crossview{r}/{p}').read_bytes()==Path(rev,tag+p).read_bytes()
 print('Verified order review',n,'A',a,'B',b,'at all four times')
assert len(list(Path('pass140').glob('*.png')))==8
for image in Path('pass140').glob('*.png'):
 for r in ['p140a','p140b']:
  assert image.read_bytes()==(Path(r)/image.name).read_bytes()
print('Eight gameplay scenes matched both reviews')
s=Path('pass140.log').read_text()
assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
logs=[l for l in Path('final142').glob('*.log') if '-engine' not in l.name]
assert len(logs)==17
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks in 17 suites')
for k in ['a','b']:
 for label in ['p140']+['ordersreview'+str(i) for i in range(136,143)]:
  f=Path(label+k+'.md')
  assert f.stat().st_size>300,f
print('16 independent review responses present')
c=Path('contacts142.log').read_text()
assert c.count('mid-stagger steps 0 resumed [3, 3]')==3 and c.count('infantry and mounted [4, 4]')==3
print('Three movement and recovery checks passed')
