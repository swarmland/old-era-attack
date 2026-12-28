from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
s=Path('match.gd').read_text()
change('match',
(s[s.index('  if strike.has("slow")'):s.index('  burst(caster,strike')],''),
(' if winner>=0 or not active(b) or a.t==b.t: return',' if winner>=0 or not active(b) or a.t==b.t or b.get("shadow_until",0.)>clock: return'),
(' b.hp=maxf(0,b.hp-d)',''' if a.get("shadow_until",0.)>clock and not solid(b):
  a.echo=minf(Warrior.ECHO_LIMIT,a.echo+minf(b.hp,d))
 b.hp=maxf(0,b.hp-d)'''),
('  b.blind=0.', '''  b.erase("taunt_until")
  b.erase("stun_until")
  b.blind=0.'''),
('   if flash:\n    b.blind','   if flash:\n    if b.get("shadow_until",0.)>clock: continue\n    b.blind'),
('func command(id:int,action:int,p:Vector2):','func command(id:int,action:int,p:Vector2,path=PackedVector2Array()):'),
(' p=clamp_map(p)\n if action>=Cmd.EQUIP',''' if Warrior.locked(self,a): return
 if a.get("dance_until",0.)>clock and action!=Cmd.MOVE: return
 if path.size():
  if action!=Cmd.SECONDARY or a.role!=Roster.WARRIOR or Warrior.front(a) or path.size()>Warrior.SAMPLES: return
  for point in path:
   if not point.is_finite() or point!=clamp_map(point): return
 p=clamp_map(p)
 if action>=Cmd.EQUIP'''),
('return cast(a,action,p)','return cast(a,action,p,path)'),
('func cast(a,i,p):','func cast(a,i,p,path=PackedVector2Array()):'),
('Warrior.cast(self,a,i,q,rad)','Warrior.cast(self,a,i,p if i==1 else q,rad,path)'),
(' var target = null\n var head',' var barrier=Warrior.barrier(self,a,start,dist)\n var intercepted=barrier<dist\n dist=barrier\n var target = null\n var head'),
(' if target and active(target) and target.t!=a.t:', ''' if intercepted and not target:
  var defender=u[Roster.slot(1-a.t,Roster.WARRIOR)]
  defender.counter_until=clock+.25
  fx(Vector2(end.x,end.z),Vector2(end.x,end.z),Color("83e5ff"),.6)
 if target and active(target) and target.t!=a.t and target.get("shadow_until",0.)<=clock:'''),
(' Dragon.update(self)\n resolve_strikes()', ''' for team in 2: Warrior.advance(self,u[Roster.slot(team,Roster.WARRIOR)])
 Dragon.update(self)
 resolve_strikes()'''),
(' if a.role==0 and a.expires<=clock: a.momentum=0\n',''),
(' if a.blind>0:\n  if a.has("camp")',' if a.blind>0 or a.get("stun_until",0.)>clock:\n  if a.has("camp")'),
(' if a.get("slow_until",0.)>clock: speed*=Warrior.slow_factor(self,a)', ''' if speed>0 and a.t<2:
  var leader=u[Roster.slot(a.t,Roster.WARRIOR)]
  if not Warrior.front(leader) and Warrior.covers(leader,a): speed*=1.08
 if a.get("swift_until",0.)>clock: speed=maxf(speed,stats[1]*1.55)
 if a.get("slow_until",0.)>clock: speed*=.6'''),
(' if speed>0: speed*=Vale.speed(a.p)',''' if speed>0: speed*=Vale.speed(a.p)
 if Warrior.forced(self,a): return Warrior.obey(self,a,stats,speed,dt)
 if a.get("dance_until",0.)>clock:
  var focus=u.get(a.target)
  walk(a,focus.p if focus and active(focus) else a.goal,dt,speed*.3)
  return'''),
('   if enemy.hp<=0 or (a.role==Roster.WIZARD and a.spell): return','   if enemy.hp<=0 or a.get("dance_until",0.)>clock or (a.role==Roster.WIZARD and a.spell): return'),
(s[s.index('  if gap<3 and (a.momentum'):s.index(' if enemy.hp<=0: return gap')],'''  if not solid(enemy):
   if Warrior.front(a):
    if gap<Warrior.CRY_RANGE[Warrior.rank(a)] and gap>3: command(a.id,0,enemy.p)
    if gap<4.5 and not Warrior.locked(self,enemy): command(a.id,1,enemy.p)
    if gap<4 and a.guard_until<=clock: command(a.id,3,enemy.p)
    if gap<15 and a.dance_until<=clock: command(a.id,2,enemy.p)
   else:
    if gap<8: command(a.id,0,enemy.p)
    if gap<6 and enemy.id<Roster.SIZE: command(a.id,3,enemy.p)
    if gap<19: command(a.id,1,enemy.p)
    if enemy.hp>0 and not plan.runner and not plan.rallying and gap>5 and gap<10:
     command(a.id,2,enemy.p)
     gap=a.p.distance_to(enemy.p)-enemy.r
'''),
(' var before=enemy.hp\n if a.k=="wizard"',' if a.k=="wizard"'),
(s[s.index('  Warrior.hit(self'):s.index(' fx(a.p,enemy.p,Color("ffc560")')],'''  a.swing_until=clock+.27
  if a.swift_until>clock: a.wait/=1.8
'''))
change('team_view',('"slow_until","pressure"','"stun_until","taunt_until","swift_until","shadow_until","dance_until","slow_until","pressure"'))
change('replication',('VERSION=17','VERSION=18'))
change('playtest/controller',('  if gap>(10. if slot==1 else 3.) or (slot==1 and gap<4.): return false','''  if m.solid(enemy) or a.dance_until>m.clock: return false
  if m.Warrior.front(a):
   if gap>[m.Warrior.CRY_RANGE[m.Warrior.rank(a)],5.,15.,4.][slot]: return false
  elif gap>[9.,20.,10.,6.][slot] or (slot==2 and gap<4.): return false'''))
