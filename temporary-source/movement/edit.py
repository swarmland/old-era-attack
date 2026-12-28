from pathlib import Path
def edit(p,*pairs):
 p=Path(p)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
