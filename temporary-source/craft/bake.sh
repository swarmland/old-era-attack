set -e
cp art/forge.py .tmp/craft/bake/art/
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python .tmp/craft/bake/art/forge.py >.tmp/craft/bake.log 2>&1 || { tail -15 .tmp/craft/bake.log; exit 1; }
python3 - <<'PY'
import json,shutil
from pathlib import Path
src=Path('.tmp/craft/bake')
a=json.load(open('.tmp/craft/kit.json'))
b=json.load(open(src/'kit.json'))
print('Changed:', [k for k in a if b[k]!=a[k]], 'Dragon faces:',len(b['dragon'][1]))
assert a.keys()==b.keys() and all(a[k]==b[k] for k in a if k not in "palace tower stable academy armory farm wheat hoard wall curtain cottage guildhall belfry bridge gold mountain water wizard archon geomancer stormbinder king".split())
shutil.copyfile(src/'kit.json','kit.json')
shutil.copyfile(src/'art/Crownfall.blend','art/Crownfall.blend')
PY
