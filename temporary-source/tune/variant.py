from pathlib import Path
s=Path('fight_times.gd').read_text()
for n,wh,wp,sp in [('a',450,1.,1.),('b',270,1.10,1.08)]:
 v=s.replace(' m.next_wave=INF',f'''  if a.role==2 and not late:
   a.cap+={wh}
   a.hp=a.cap
   a.power*={wp}
  if late and a.role==1:
   if a.gold>=112 and a.tuning[0]==0: m.command(a.id,m.Cmd.TUNE,a.p)
   a.power*={sp}
 m.next_wave=INF''')
 v=v.replace('     for late in [false,true]:','     for late in [false,true]:\n      if (late and 1 not in [r,other]) or (not late and other!=2): continue')
 Path('.tmp/tune/'+n+'.gd').write_text(v)
