from pathlib import Path
def edit(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  if isinstance(a,tuple):
   i=s.index(a[0]); j=s.index(a[1],i); s=s[:i]+b+s[j:]
  else:
   assert a in s,a
   s=s.replace(a,b)
 p.write_text(s)
