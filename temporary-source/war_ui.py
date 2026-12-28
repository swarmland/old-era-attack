from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
s=Path('match.gd').read_text()
change('game',
('var tap_fire=false','var tap_fire=false\nvar stroke=PackedVector2Array()'),
('func reset(msg=""):','func reset(msg=""):\n stroke.clear()'),
('func act(tick:int,i:int,p:Vector2):','func act(tick:int,i:int,p:Vector2,path:PackedVector2Array):'),
('elapsed): local_command(slot,i,p)','elapsed): local_command(slot,i,p,path)'),
('func local_command(id,i,p):','func local_command(id,i,p,path=PackedVector2Array()):'),
('var accepted=sim.command(id,i,p)','var accepted=sim.command(id,i,p,path)'),
('func issue(i,p=aim_point()):','func issue(i,p=aim_point(),path=PackedVector2Array()):'),
('local_command(me,i,p)','local_command(me,i,p,path)'),
('act.rpc_id(1,last_state_tick,i,p)','act.rpc_id(1,last_state_tick,i,p,path)'),
(' if tutorial and tutorial_input(e): return',''' if stroke.size():
  if me<0 or not active_input() or sim.u[me].hp<=0 or (e is InputEventKey and e.keycode==KEY_ESCAPE):
   stroke.clear()
  elif e is InputEventMouseMotion:
   var point=sim.clamp_map(world.point(e.position))
   if stroke.size()<Match.Warrior.SAMPLES and stroke[-1].distance_to(point)>=.55: stroke.append(point)
  elif e is InputEventKey and e.keycode==KEY_E and not e.pressed:
   var path=stroke
   stroke=PackedVector2Array()
   issue(Cmd.SECONDARY,path[-1],path)
   return
 if tutorial and tutorial_input(e): return'''),
(' if i>=0 and e.shift_pressed and player_role==Roster.WIZARD:', ''' if i==Cmd.SECONDARY and player_role==Roster.WARRIOR and not Match.Warrior.front(sim.u[me]):
  stroke=PackedVector2Array([sim.clamp_map(aim_point())])
  return
 if i>=0 and e.shift_pressed and player_role==Roster.WIZARD:'''))
s=Path('hud.gd').read_text()
change('hud',
(s[s.index(' if a.frenzy'):s.index('const S=preload')],''' var cam=game.world.cam
 if game.stroke.size():
  var points=PackedVector2Array()
  for p in W.trace_path(a.p,game.stroke):
   var pos=game.world.pos(p,.22)
   if cam.is_position_behind(pos): break
   points.append(cam.unproject_position(pos))
  if points.size()>1:
   draw_polyline(points,INK,9,true)
   draw_polyline(points,Color("98ffdb"),4,true)
   diamond(points[-1].x,points[-1].y,8,IVORY)
 var shadow=a.get("shadow_until",0.)>sim.clock
 if shadow:
  var angle=Vector2(sin(a.face),cos(a.face))
  var fan=PackedVector2Array([cam.unproject_position(game.world.pos(a.p))])
  for j in 17:
   var edge=game.world.pos(a.p+angle.rotated((j-8)*PI/32.)*9.,.1)
   if cam.is_position_behind(edge): return
   fan.append(cam.unproject_position(edge))
  draw_colored_polygon(fan,Color("ad78ff39"))
  draw_polyline(fan,Color("c8afff"),2,true)
 var key="shadow_until" if shadow else ("dance_until" if W.front(a) else "swift_until")
 var seconds=a.get(key,0.)-sim.clock
 if seconds>0:
  var buff="Dark Side   +%d"%a.echo if shadow else ("Axe Dance" if W.front(a) else "Swift of Grace")
  box(18,y,259,26,INK)
  label(148,y+18,"%s   %.1fs"%[buff,seconds],15,col,bold,true)

'''),
('  if b.k=="warrior": art.guard_arc','''  if b.get("stun_until",0.)>sim.clock or b.get("taunt_until",0.)>sim.clock:
   label(q.x,q.y-26,"STUN" if b.get("stun_until",0.)>sim.clock else "TAUNT",13,GOLD,bold,true)
  if b.k=="warrior": art.guard_arc'''),
(s[s.index('   for i in 3: box(left+58'):s.index(' explain(Rect2(mid-394')],'''   detail=W.AURA_TEXT[race]
   if W.front(a):
    for i in 4: box(left+43*i,bottom-75,39,7,GOLD if i<=W.rank(a) else LINE)
    label(left+211,bottom-65,"%d%% +8"%roundi(W.PROTECTION[W.rank(a)]*100),14,GOLD,bold,true)
    detail+=" Ranks at levels 1, 4, 7 and 10."
   else:
    label(left,bottom-65,"Light Step    +8%    ·    8 m",14,GOLD,bold)
'''),
('var empowered=r==0 and j==0 and a.momentum==W.MAX_STACKS','var empowered=r==0 and j==3 and maxf(a.get("dance_until",0.),a.get("shadow_until",0.))>sim.clock'),
('var duration=Loadouts.cooldown(r,race,j)','var duration=W.cooldown(a,j) if r==0 else Loadouts.cooldown(r,race,j)'),
(s[s.index('   if r==Roster.WARRIOR:\n    if j==0'):s.index('   if r==2: help=art.wizard_tip')],'''   if r==Roster.WARRIOR and j==0 and W.front(a):
    help+="   %d m  ·  %.1fs"%[W.CRY_RANGE[W.rank(a)],W.CRY_TIME[W.rank(a)]]
'''))
change('hud_art',(' if race>0:\n  match role:\n   Roster.WARRIOR: return 16+(race-1)*4+slot',''' if role==Roster.WARRIOR: return [18,21,2,0][slot] if race in [0,3] else [26,24,17,27][slot]
 if race>0:
  match role:'''),('"Q READY" if success and b.cd[0]<=0 else ("BLOCK" if success else "GUARD")','"BLOCK" if success else "SHIELD"'))
change('render_review',('  g.sim.u[role].momentum=3\n  g.sim.u[role].expires=4.','  g.sim.u[role].level=10'))
change('test_balance',('a.shield==.5 and a.frenzy==2.5,"Frenzy has half a second of protection"','a.shield==0 and a.guard_until==4.,"Orc protection is directional"'),('is_equal_approx(a.hp,104.95),"Frenzy restores 15 percent of actual damage"','is_equal_approx(a.hp,100.),"Shield does not steal health"'))
change('test_authority',(' var home=fighter.p',' fighter.lineage=Roster.Race.ORC\n var home=fighter.p'),(' host.clock=1.\n check(not projector',' host.clock=host.Warrior.GUARD_TIME\n check(not projector'))
change('test_wizard',('45*1.06),"Frost pulse gains Vanguard\'s Call in formation"','45),"Defensive aura does not amplify Frost pulse"'),("Leaving Vanguard's aura before impact removes the spell bonus","Moving the Vanguard does not change spell damage"))
