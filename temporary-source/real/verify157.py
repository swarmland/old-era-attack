from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('SHOT ','STAGE '))]
for n,a,b in [(150,150,149),(151,150,151),(152,152,149),(153,152,153),(154,154,153),(155,149,154),(156,154,156),(157,157,156)]:
 src,pair,review=('stages','stagepair','stagereview') if n>=156 else ('yard','yardpair','yardreview')
 assert len(events(src,a))==(36 if n>=156 else 6)
 assert events(src,a)==events(src,b)
 for tag,r in [('A',a),('B',b)]:
  for v in ['first','hero','army']:
   for t in (['eaves','tile'] if n>=156 else ['early','mid']):
    name=v+t+'.png'
    for dest in [pair+str(n),review+str(n)+'a',review+str(n)+'b']:
     assert Path(src+str(r),name).read_bytes()==Path(dest,tag+name).read_bytes()
 for label in ['a','b']:assert Path(f'{review}{n}{label}.md').stat().st_size>300
 print(review,n,'verified A',a,'B',b)
logs=[l for l in Path('final157').glob('*.log') if '-engine' not in l.name]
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

for n in [154,157]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')
