from edit import edit
edit('world.gd',('signal effects_ready(events,visibility)','signal effects_ready(events,visibility)\nsignal footstep(hero)'),(''' if view_model.visible:
  var a = sim.u[me]
  if a.hp>0:
   view_model.style(a,sim.clock,dt)
   damage.held_pose=view_model.transform
  else:
   # The simulation may already have selected a different slot for revival.
   view_model.transform=damage.held_pose
   view_model.halo.visible=false
  damage.hands(view_model)''',''' if view_model.visible and sim.u[me].hp<=0:
  # The simulation may already have selected a different slot for revival.
  view_model.transform=damage.held_pose
  view_model.halo.visible=false
  damage.hands(view_model)'''),('  if b.id==me and b.k=="shooter" and not eagle: shown=false','''  if b.id==me and b.k=="shooter" and not eagle:
   shown=false
   if b.hp>0 and n is Gait:
    # Keep the same stride in eagle view and first person without skinning
    # the hidden body. Drive hand sway from displacement, even at a wall.
    var target=pos(b.p)
    var snap=target.distance_squared_to(n.position)>25.
    var delta=Vector3.ZERO if snap else (target-n.position)*(1.-exp(-18.*dt))
    n.position=target if snap else n.position+delta
    var distance=Vector2(delta.x,delta.z).length()/maxf(.65,n.scale.y)
    var contact=n.advance_stride(distance,dt)
    if b.lift<=0. and (contact or n.previous_height>0.) and not b.prone:
     footstep.emit(b)
     if sim.Vale.submerged(b.p): impacts.splash(n.position,detail)
    n.previous_height=b.lift
    if view_model.visible:
     view_model.style(b,sim.clock,dt,n,delta)
     damage.held_pose=view_model.transform
     damage.hands(view_model)'''),('   if footfall and not menu and sim.Vale.submerged(b.p):\n    impacts.splash(n.contact_point(),detail)','''   if footfall and not menu and not b.get("prone",false):
    if b.id==me: footstep.emit(b)
    if sim.Vale.submerged(b.p): impacts.splash(n.contact_point(),detail)'''))
edit("game.gd",(" world.effects_ready.connect(play_battle)"," world.effects_ready.connect(play_battle)\n world.footstep.connect(sound.footstep)"))
edit("sound.gd",("var last_pos=Vector2.INF\nvar stride=0.\n",""),(" last_pos=Vector2.INF\n stride=0.\n",""),(''' var distance=hero.p.distance_to(last_pos)
 last_pos=hero.p
 if hero.hp<=0 or hero.role==Roster.KING or distance>4.:
  stride=0.
  return''',''' if hero.hp<=0: return'''),('''  if hero.lift>0 or hero.prone: return
 stride+=distance
 if stride>=2.1:
  stride=fmod(stride,2.1)
  cue("step",-25 if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19)''','''
func footstep(hero):
 if hero.hp<=0 or hero.role==Roster.KING: return
 if hero.role==Roster.SHOOTER and (hero.lift>0 or hero.prone): return
 cue("step",-25 if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19)'''))
edit('arc.gd',('var stride=0.','var stride=0.\nvar lateral=0.'),('func style(a,clock,dt):','func style(a,clock,dt,gait=null,delta=Vector3.ZERO):'),(' var speed=a.move.length()*FPS.pace(a)',''' var speed=gait.pace if gait else 0.
 var side=delta.dot(get_parent().basis.x)/maxf(.001,dt)
 lateral=lerpf(lateral,clampf(side*.18,-1.,1.),1.-exp(-11.*dt))'''),(' phase+=dt*stride*10.',' if gait: phase=gait.phase'),(' offset+=Vector3(-.058,-.052,.017)*running',''' offset+=Vector3(-.058,-.052,.017)*running
 offset.x-=.024*lateral*(1.-.83*focus)'''),(' rotation.z+=motion.roll*brace-.08*motion.hand',' rotation.z+=motion.roll*brace-.08*motion.hand+.046*lateral*(1.-.83*focus)'))
edit('test_sound.gd',(' check(bank.stride==0.,"Teleports skip footsteps")',' check(bank.voices.all(func(v): return not v.playing),"Teleports skip footsteps")'),(' hero.p+=Vector2.RIGHT*2.5\n bank.movement(hero)',''' hero.lift=.2
 bank.footstep(hero)
 hero.lift=0.
 hero.prone=true
 bank.footstep(hero)
 check(bank.voices.all(func(v): return not v.playing),"Airborne and prone motion stay quiet")
 hero.prone=false
 bank.footstep(hero)'''))
