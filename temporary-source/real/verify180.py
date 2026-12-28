from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(175,175,169),(176,169,176),(177,177,169),(178,169,178),(179,179,169)]:
 prefix='side' if n<177 else 'profile'
 for tag,r in [('A',a),('B',b)]:
  assert len(events(prefix,r))==4
  for key in ['climb','descent','level','cross']:
   src=Path(prefix+str(r),key+'.png')
   for dest in ['spair'+str(n),'sidecheck'+str(n)+'a','sidecheck'+str(n)+'b']:
    assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'sidecheck{n}{label}.md').stat().st_size>300
 print('Side',n,'verified A',a,'B',b)
for n,a,b in [(170,167,170),(171,171,167),(172,171,172),(173,173,167),(174,173,174)]:
 assert len(events('grade',a))==6 and events('grade',a)==events('grade',b)
 for tag,r in [('A',a),('B',b)]:
  for src in Path('grade'+str(r)).glob('*.png'):
   for dest in ['gpair'+str(n),'gcheck'+str(n)+'a','gcheck'+str(n)+'b']:
    assert src.read_bytes()==Path(dest,tag+src.name).read_bytes()
 for label in ['a','b']:assert Path(f'gcheck{n}{label}.md').stat().st_size>300
 print('Summit',n,'verified A',a,'B',b)
logs=[l for l in Path('final180').glob('*.log') if '-engine' not in l.name]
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

for n in [175,177,179,180]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')
