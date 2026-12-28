from pathlib import Path
import json,math,shutil
d=Path('.tmp/realism')
old=json.loads((d/'original/kit.json').read_bytes())
new=json.loads((d/'kit.json').read_bytes())
keys='warrior shooter wizard king sun_knight stonewarden reaver archon geomancer stormbinder king_elf king_dwarf shooter_elf shooter_dwarf'.split()
assert new.keys()==old.keys()
print('unexpected changes',[k for k in old if old[k]!=new[k] and k not in keys])
for k in keys:
 v,f,oc=new[k]
 assert new[k]!=old[k] and len(oc)==len(v)
 assert {r[4] for r in f}=={r[4] for r in old[k][1]}
 assert all(math.isfinite(a) for pt in v for a in pt)
 assert all(0<=i<len(v) for row in f for i in row[1:4])
print('triangles',sum(len(old[k][1]) for k in keys),sum(len(new[k][1]) for k in keys))
assert all(old[k]==new[k] for k in old if k not in keys)
shutil.copyfile(d/'kit.json','kit.json')
