from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(181,181,180),(182,181,182),(183,183,180),(184,180,184),(186,186,184)]:
 for tag,r in [('A',a),('B',b)]:
  assert len(events("clash",r))==4
  for key in ['orders','reaction','settling','after']:
   src=Path("clash"+str(r),key+'.png')
   for dest in ['clashpair'+str(n),'clashcheck'+str(n)+'a','clashcheck'+str(n)+'b']:
    assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'clashcheck{n}{label}.md').stat().st_size>300
 print('HUD',n,'verified A',a,'B',b)
logs=[l for l in Path('final186').glob('*.log') if '-engine' not in l.name]
assert len(logs)==17
total=0
for p in logs:
 lines=p.read_text().splitlines()
 assert all('ERROR:' not in l or 'noErr' in l for l in lines),p
 count=sum(l.startswith('PASS ') for l in lines)
 assert count>0
 total+=count
print(total,'checks in 17 suites')
urls=re.findall(r'\]\(([^)]+)\)',Path('results.md').read_text())
anchors=['#'+h.lower().replace(' ','-') for h in re.findall(r'^## (.+)$',Path('results.md').read_text(),re.M)]
for url in urls:
 if url.startswith('#'):
  assert url in anchors,url
  continue
 assert Path(url.split("?")[0]).is_file() and Path(url.split("?")[0]).stat().st_size,url
print(len(urls),'links verified')

for n in [185,186]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')

assert len(events('crossview',186))==12
for tag in ['a','b']:
 assert Path(f'spellcheck186{tag}.md').stat().st_size>300
 for f in Path('crossview186').glob('*.png'):
  assert f.read_bytes()==Path(f'spellcheck186{tag}',f.name).read_bytes()
print('12 simulated encounter frames matched both reviews')
