from pathlib import Path
import re
def events(prefix,n):
 s=Path(f'{prefix}{n}.log').read_text()
 assert 'SCRIPT ERROR' not in s and 'SHADER ERROR' not in s
 return [l for l in s.splitlines() if l.startswith(('MARK ','TIME ','MARCH ','GOAL ','PRINTS ','FX '))]
for n,a,b,live in [(144,144,143,False),(145,144,145,False),(146,146,145,False),(146,143,146,True),(147,146,147,False),(148,148,147,False),(148,148,143,True),(147,147,143,True)]:
 src,pair,review=('crossview','afterpair','aftermath') if live else ('earth','earthpair','earthreview')
 assert len(events(src,a))==(48 if live else 6)
 assert events(src,a)==events(src,b)
 for tag,r in [('A',a),('B',b)]:
  for v in ['first','hero','army']:
   for t in (['fall','clash'] if live else ['hot','cold']):
    name=v+t+'.png'
    for dest in [pair+str(n),review+str(n)+'a',review+str(n)+'b']:
     assert Path(src+str(r),name).read_bytes()==Path(dest,tag+name).read_bytes()
 for label in ['a','b']:assert Path(f'{review}{n}{label}.md').stat().st_size>300
 print(review,n,'verified A',a,'B',b)
logs=[l for l in Path('final147').glob('*.log') if '-engine' not in l.name]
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

for n in [147,148]:
 assert len(list(Path(f'pass{n}').glob('*.png')))==8
 events('pass',n)
 for tag in ['a','b']:
  assert Path(f'p{n}{tag}.md').stat().st_size>300
  for f in Path(f'pass{n}').glob('*.png'):
   assert f.read_bytes()==Path(f'p{n}{tag}',f.name).read_bytes()
 print(n,'eight broad images matched both reviews')
c=Path('contacts147.log').read_text()
assert c.count('mid-stagger steps 0 resumed [3, 3]')==3 and c.count('infantry and mounted [4, 4]')==3
print('Three movement and recovery checks passed')
