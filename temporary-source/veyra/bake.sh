set -e
cp art/forge.py .tmp/veyra/bake/art/
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python .tmp/veyra/bake/art/forge.py >.tmp/veyra/bake.log 2>&1 || { tail -15 .tmp/veyra/bake.log; exit 1; }
python3 - <<'PY'
import json,shutil
from pathlib import Path
src=Path('.tmp/veyra/bake')
a=json.load(open('.tmp/veyra/kit.json'))
b=json.load(open(src/'kit.json'))
print('Changed:', [k for k in a if b[k]!=a[k]], 'Dragon faces:',len(b['dragon'][1]))
assert a.keys()==b.keys() and all(a[k]==b[k] for k in a if k!='dragon')
shutil.copyfile(src/'kit.json','kit.json')
shutil.copyfile(src/'art/Crownfall.blend','art/Crownfall.blend')
PY
