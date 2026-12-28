from pathlib import Path
def edit(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('commands',('BACKUP=14, RALLY=15,','BACKUP=14, RALLY=15, RESCUE=16,'),(' if action==MOVE: return not',' if action==RESCUE: return role!=Roster.KING\n if action==MOVE: return not'))
edit('game',('  if e.keycode==KEY_B: issue(Cmd.RECALL)','  if e.keycode==KEY_G and player_role!=Roster.KING: issue(Cmd.RESCUE,Vector2.ZERO)\n  if e.keycode==KEY_B: issue(Cmd.RECALL)'))
edit('replication',('const VERSION=7','const VERSION=8'))
edit('match',('const Production=','const Rescue=preload("res://resurrection.gd")\nconst Production='),('  b.respawn=8.+2.*mini(5,floori(clock/300.))\n  b.respawn_time=b.respawn','  Rescue.die(self,b)'),('  Cmd.RECALL: return recall(a)','  Cmd.RECALL: return recall(a)\n  Cmd.RESCUE: return Rescue.toggle(self,a)'),('func recall(a):','func recall(a):\n if Rescue.carried(self,a): return note(a,"G   Drop your teammate before recalling")'),(' reset_index()\n\nfunc update_economy',' reset_index()\n if winner<0: Rescue.update(self)\n\nfunc update_economy'),('   a.respawn-=dt\n   if a.respawn<=0 and a.role!=3:\n    a.hp=a.cap\n    a.p=a.home\n    a.goal=a.p\n    a.shield=3','   if a.role==Roster.KING: return\n   a.respawn-=dt\n   if a.respawn<=.00001: Rescue.revive(self,a)'),(' if player and a.role in [1,2]:\n  if clock-a.stamp',' if hero and not player and Rescue.carried(self,a):\n  walk(a,Rescue.shrine(a.t),dt,speed)\n  return\n if player and a.role in [1,2]:\n  if clock-a.stamp'))
edit('production',(' if not sim.open_space(p,radius(sim,index)):', ' if p.distance_to(sim.Rescue.shrine(t))<sim.Rescue.RADIUS+radius(sim,index): return "Keep the resurrection shrine clear"\n if not sim.open_space(p,radius(sim,index)):'))
edit('test_king',('respawn==8','respawn==12'))
edit('test_stronghold',(' var delays={0:8,299:8,300:10,1200:16,2400:18}\n for seconds in delays:\n  m=Match.new()\n  m.clock=seconds\n  m.hurt(m.u[0],m.u[5],m.u[5].cap)\n  check(m.u[5].respawn==delays[seconds],"Respawn delay at %ds"%seconds)',''' for level in [1,2,5,9,10]:
  m=Match.new()
  m.clock=1500.
  m.u[4].level=level
  m.hurt(m.u[0],m.u[4],m.u[4].cap)
  check(m.u[4].respawn==10+2*level,"Respawn delay at level %d"%level)'''))
