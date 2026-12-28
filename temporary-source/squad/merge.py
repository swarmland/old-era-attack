from pathlib import Path
import json,sys
d=Path('recordings/squad')
n=int(sys.argv[1])
base=max(int(x.stem) for x in d.glob('*.json') if x.stem.isdigit() and int(x.stem)<n)
orders=json.loads((d/f'{base}.json').read_text())
for i,o in enumerate(orders):
 p=Path(f'.tmp/squad/orders/{n}-{i}.json')
 change=json.loads(p.read_text())
 print(i,change)
 o.update(change)
 assert 'reason' in change and set(o.get('route',[])+o.get('sites',[])+o.get('orders',[]))<=set('spring gold wood stone plain grove quarry lake mid shrine dragon home gate court king'.split())
p=d/f'{n}.json'
assert not p.exists()
p.with_suffix('.tmp').write_text(json.dumps(orders,indent=2))
p.with_suffix('.tmp').rename(p)
