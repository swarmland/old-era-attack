from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
def poses(r):
 lines=Path(f'hand{r}.log').read_text().splitlines()
 assert not any('Stale first-person' in l for l in lines)
 rows=[l for l in lines if l.startswith("POSE ")]
 assert len(rows)==6 and all('slot 4' in l for l in rows)
 assert len(events('hand',r))==6
 return rows
for n,a,b in [(212,211,212),(213,213,212),(214,211,214),(215,215,211)]:
 for tag,r in [('A',a),('B',b)]:
  assert poses(r)==poses(211)
  for key in ['shade','sun','turn','aim','reload','fire']:
   src=Path(f'hand{r}',key+'.png').read_bytes()
   assert len(src)>50000
   for label in 'ab':
    assert Path(f'handcheck{n}{label}',tag+key+'.png').read_bytes()==src
    assert Path(f'handcheck{n}{label}.md').stat().st_size>300
 print(n,'all 6 poses and both review sets matched',a,b)
assert Path('icon214/shop.webp').read_bytes()==Path('../../ui/armory.webp').read_bytes()
import subprocess
subprocess.run(['python3','atlascheck.py','214'],check=True)
subprocess.run(['python3','sides.py'],check=True)
logs=[l for l in Path('final215').glob('*.log') if '-engine' not in l.name]
assert len(logs)==18
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks in 18 suites')
urls=re.findall(r'\]\(([^)]+)\)',Path('results.md').read_text())
anchors=['#'+h.lower().replace(' ','-') for h in re.findall(r'^## (.+)$',Path('results.md').read_text(),re.M)]
for url in urls:
 if url.startswith('#'):
  assert url in anchors,url
  continue
 assert Path(url.split("?")[0]).is_file() and Path(url.split("?")[0]).stat().st_size,url
print(len(urls),'links verified')

for n in [211,214,215]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')

assert len(events('remote',215))==4
for role in (2,3):
 assert f'CARRIED {role} slot 4 actual true visible true' in Path('remote215.log').read_text()
print('Both remote views use slot 4')
subprocess.run(['python3','illumination.py'],check=True)
