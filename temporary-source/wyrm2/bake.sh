set -e
cp art/forge.py .tmp/wyrm2/bake/art/
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python .tmp/wyrm2/bake/art/forge.py >.tmp/wyrm2/bake.log 2>&1 || { tail -15 .tmp/wyrm2/bake.log; exit 1; }
python3 - <<'PY'
import json,shutil
from pathlib import Path
src=Path('.tmp/wyrm2/bake')
a=json.load(open('.tmp/wyrm2/orig/kit.json'))
b=json.load(open(src/'kit.json'))
print('Changed:', [k for k in a if b[k]!=a[k]], 'Dragon faces:',len(b['dragon'][1]))
assert a.keys()==b.keys() and all(a[k]==b[k] for k in a if k!='dragon')
shutil.copyfile(src/'kit.json','kit.json')
shutil.copyfile(src/'art/Crownfall.blend','art/Crownfall.blend')
PY
