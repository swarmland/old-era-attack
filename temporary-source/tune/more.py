from pathlib import Path
s=Path('fight_times.gd').read_text()
for n,wh,wp,sh in [('c',450,1.12,500),('d',540,1.15,750)]:
 v=s.replace(' m.next_wave=INF',f'''  if a.role==2:
   if not late:
    a.cap+={wh}
    a.hp=a.cap
   a.power*={wp} if not late else 1.06
  if late and a.role==1:
   a.cap+={sh}
   a.hp=a.cap
 m.next_wave=INF''')
 v=v.replace('     for late in [false,true]:','     for late in [false,true]:\n      if r==other or (not late and other!=2): continue')
 Path('.tmp/tune/'+n+'.gd').write_text(v)
