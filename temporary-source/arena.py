from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('fight_times',('seed_index,late,lineups=[]','seed_index,late,lineups=[],levels=[10,10]'),('   for j in 18: m.reward(a,0,50)\n   for j in 10: m.equip_bot(a)','''   var level=levels[a.t]
   for j in level-1:
    m.reward(a,0,100)
    m.equip_bot(a)
   for j in maxi(0,11-level): m.equip_bot(a)'''))
