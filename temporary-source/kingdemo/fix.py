from pathlib import Path
for name in ['base','game/battle.gd','game/clash.gd','game/duel.gd']:
 f=Path(name)
 t=f.read_text().replace(' m.clock=42.', ''' for idx in [0,2,4,6]:
  m.u[idx].level=14
  m.u[idx].ranks.assign([4,4,4,2])
  m.u[idx].points=0
 for idx in [1,5]:
  m.u[idx].gold=800
  m.command(idx,m.Cmd.BUY_GUN,m.u[idx].p)
  m.u[idx].weapon=0
 m.clock=42.''')
 if name.endswith('duel.gd'):
  f=Path('game/pickup.gd')
  t=t.replace('[0,1,2,3]:','[0,1,3]:').replace('m.u[i].hp=44.', 'm.u[i].cap=150.; m.u[i].hp=44.').replace('m.u[5].hp=55.', '''m.u[5].cap=155.
   m.u[5].hp=55.
   a.hp=18000.
   a.cap=18000.
   m.crowns[0].fort.ready=true
   for j in 4: charge(unit("cavalry",0,p+Vector2(6+j,-2-j)),target.p)''').replace('394,-238','398,-238').replace('380,-240','374,-240').replace('if f<42 or f>138','if f<33 or f>138')
 f.write_text(t)
