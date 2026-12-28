exec(open('.tmp/damage/first.py').read().split("edit('game'")[0])
edit("damage_motion",
 (" if a.hp<=0. and health>0.: struck=clock\n",""),
 (' var rebound=sin(PI*clampf((down-.88)/.19,0.,1.))',' var rebound=sin(PI*clampf((down-FALL)/.19,0.,1.))'),
 (' cam.rotation=Vector3(lerpf(start_pitch,.055,fall)-.16*sin(PI*fall),start_yaw,side*(.99*fall-.045*rebound))',''' # Ease the horizon back while reading the respawn panel.
 var roll=.83*fall-.045*rebound-.69*smoothstep(1.02,1.95,down)
 cam.rotation=Vector3(lerpf(start_pitch,.055,fall)-.16*sin(PI*fall),start_yaw,side*roll)'''))
edit("collapse",
 ('  bend(model,limb+"UpLeg",Vector3(-knee,.08*s,s*.14*fall),loose)','''  var heel=0. if prone else .105*fall
  bend(model,limb+"UpLeg",Vector3(heel-knee,.08*s,s*.14*fall),loose)'''),
 (' var basis=origin.basis.slerp(Basis.from_euler(Vector3(lean,twist,.04*side)),smoothstep(0.,.26,t))',''' var roll=.04*side+.19*side*fold
 var basis=origin.basis.slerp(Basis.from_euler(Vector3(lean,twist,roll)),smoothstep(0.,.26,t))'''))
edit('world',
 ('  view_model.style(a,sim.clock,dt)\n  damage.hands(view_model)','''  if a.hp>0:
   view_model.style(a,sim.clock,dt)
   damage.held_pose=view_model.transform
  else:
   # The simulation may already have selected a different slot for revival.
   view_model.transform=damage.held_pose
   view_model.halo.visible=false
  damage.hands(view_model)'''),
 ('    n.fall(b.id,b.respawn_time-b.respawn+damage.between)','''    n.fall(b.id,b.respawn_time-b.respawn+damage.between)
    for prop in n.champion_rig.equipment: prop.visible=not b.has("carrier")'''))
edit("damage_motion",("var show_hands=false","var show_hands=false\nvar held_pose=Transform3D.IDENTITY"))
edit("gait",("  champion_rig.transform=Transform3D.IDENTITY","  champion_rig.transform=Transform3D.IDENTITY\n  for prop in champion_rig.equipment: prop.visible=true"))
edit('test_motion',(' check(not actor.visible,"First-person carrier has no obstructing body")',''' check(not actor.visible,"First-person carrier has no obstructing body")
 check(not model.equipment[0].visible,"Discarded items do not float around a carrier")'''),(' check(actor.collapse==null and model.transform.is_equal_approx(standing),"Revival restores the standing rig")',''' check(actor.collapse==null and model.transform.is_equal_approx(standing) and model.equipment[0].visible,"Revival restores the standing rig and equipment")
 var hero=sim.u[4]
 hero.hp=hero.cap
 hero.p=shooter.p+Vector2(0,-6.)
 world.render(sim,1,.016)
 hero.p=Vector2(500.,390.)
 world.render(sim,1,.016)
 check(world.departures.is_empty(),"Losing sight of an enemy does not announce a death")'''))
