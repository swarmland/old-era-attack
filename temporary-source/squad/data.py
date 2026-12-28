import re,json,math
from pathlib import Path
d=Path('recordings/squad')
r=[json.loads(x) for x in (d/'trace.jsonl').read_text().splitlines()]
o=sorted([[int(p.stem), [a['reason'] for a in json.loads(p.read_text())]] for p in d.glob('*.json') if p.stem.isdigit()])
c=sorted([[int(t)/10,int(role)] for p in Path('.tmp/squad/film').glob('*.log') for t,role in re.findall(r'CUT (\d+) (\d+)',p.read_text())])
s=[[a['held'], round(a['study']/32.4),*[math.ceil(z/36) for z in a['keep']]] for a in r[:-2]+[r[-1]]]
(d/'match.js').write_text(''.join('const '+key+'='+json.dumps(v,separators=(',',':'))+';\n' for key,v in dict(orders=o,cuts=c,stats=s).items()))
print('orders/cuts/stats',len(o),len(c),len(s),c[-1])
