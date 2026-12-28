from edit import edit
edit("world.gd",('const Veyra=', 'const ShipModel=preload("res://ship_model.gd")\nconst Veyra='),('preload("res://ship_model.gd").','ShipModel.'))
edit('graphics_check.gd',('  if not actor.visible or not (actor is Gait): continue','''  if not actor.visible: continue
  if not actor.transform.is_finite():
   push_error("Non-finite transform on actor %s frame %d"%[id,frame_number])
   failed=true
   return
  if not (actor is Gait): continue'''),('  for socket in actor.arms+actor.feet:', '''  # Include the props. A bad scale can distort the mesh long before
  # its hand socket moves outside the actor's bounds.
  for prop in actor.champion_rig.equipment:
   if not prop.visible: continue
   var scale=prop.basis.get_scale()
   if prop.transform.is_finite() and scale.length_squared()<16.: continue
   push_error("Invalid prop transform on actor %s frame %d"%[id,frame_number])
   failed=true
   return
  for socket in actor.arms+actor.feet:'''),(' sim.Dragon.provoke(sim)\n var guard=',''' sim.Dragon.provoke(sim)
 sim.Dragon.hatch(sim,2)
 var ferry=sim.spawn("transport",0,points[2])
 var guard='''),('  guard.p=point+', '''  ferry.p=points[2]+Vector2.from_angle(.49*t)*4.
  ferry.face=-.49*t
  for id in sim.raid.brood:
   var young=sim.u[id]
   var angle=sim.clock*.68+young.phase
   young.p=sim.Dragon.DEN+Vector2.from_angle(angle)*6.
   young.face=PI-angle
   young.wait=1.6-fmod(t,1.6)
  guard.p=point+'''),('  scout.weapon=int(t/2.)%9','''  scout.duck=smoothstep(.2,.51,phase)*(1.-smoothstep(1.4,1.7,phase))
  scout.crawl=smoothstep(3.,3.35,phase)*(1.-smoothstep(4.56,4.91,phase))
  scout.lift=maxf(0.,1.-pow((phase-7.36)/.36,2))
  scout.weapon=int(t/2.)%9'''))
