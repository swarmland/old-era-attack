"""Print the root-level code dependency graph for planning the layout."""
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]).resolve()
EXT = (".gd", ".gdshader", ".gdshaderinc")
files = sorted(p.name for p in ROOT.iterdir() if p.suffix in EXT)
names = set(files)
ref = re.compile(r'"(?:res://)?([A-Za-z0-9_]+\.(?:gd|gdshader|gdshaderinc))"')
dyn = re.compile(r'"res://"\s*\+')
out = {}
for f in files:
    text = (ROOT / f).read_text(errors="replace")
    deps = sorted({m for m in ref.findall(text) if m in names and m != f})
    out[f] = deps
    flag = " DYN" if dyn.search(text) else ""
    print(f"{f}{flag}: {' '.join(deps)}")
rev = {f: [] for f in files}
for f, deps in out.items():
    for d in deps:
        rev[d].append(f)
print("\n# reverse")
for f in files:
    print(f"{f} <- {' '.join(rev[f])}")
