from edit import edit
edit('veyra.gd',('func pose(sim,b,dt=0.):\n var t=sim.clock','''func pose(sim,b,dt=0.,between=0.):
 var t=sim.clock+between'''),('''  body.position.y=sim.Dragon.height(b,t)-.48
  body.rotation.x=-.026+.062*cos(beat)
  body.rotation.z=.19*sin(t*1.4+b.phase)''','''  # Climb and bank independently of the wing stroke. The visual body
  # stays centred on the height used by the simulation.
  var climb=cos(t*2.3+b.phase)
  var bank=clampf(angle_difference(rotation.y,b.face),-.67,.67)
  var target=-.43*bank+.093*sin(t*1.4+b.phase)
  body.position.y=sim.Dragon.height(b,t)-.48
  body.rotation.x=-.026-.149*climb+.042*cos(beat)
  body.rotation.z=lerpf(body.rotation.z,target,1.-exp(-7.2*dt) if dt>0. and t>=last_sample and t-last_sample<.24 else 1.)
  # The hatchling attack timer restarts at 1.6, well above spawn wait.
  surge=smoothstep(1.23,1.52,b.wait-between)'''),(' var lead=0. if small else clampf(angle_difference(rotation.y,b.face),-.66,.66)',' var lead=clampf(angle_difference(rotation.y,b.face),-.66,.66)'),('  var flap=sin(beat+.14*i)','''  var flap=sin(beat+.14*i)
  if small: flap=sin(beat+.14*i+.22*cos(beat))'''),('  wings[i].position=','  if small: sweep+=side*.24*body.rotation.z\n  wings[i].position='))
edit("ship_model.gd",('# One indexed mesh','''# Sample two crossing swells at the hull, with pitch along the bow
# and roll across it. Adjacent ships ride the same crest.
static func sail(node,ship,clock,dt):
 var a=clock*1.67+ship.p.dot(Vector2(.24,.35))
 var b=clock*1.13+ship.p.dot(Vector2(-.39,.12))
 var slope=Vector2(.24,.35)*(.078*cos(a))+Vector2(-.39,.12)*(.036*cos(b))
 var bow=Vector2(sin(node.rotation.y),cos(node.rotation.y))
 var turn=clampf(angle_difference(node.rotation.y,ship.face),-.54,.54)
 var damping=1.-exp(-5.7*dt)
 node.rotation.z=lerpf(node.rotation.z,-slope.dot(bow.orthogonal())-.13*turn,damping)
 node.rotation.x=lerpf(node.rotation.x,-slope.dot(bow),damping)
 return .078*sin(a)+.036*sin(b)

# One indexed mesh'''))
edit("world.gd",(' var menu = me<0\n forest_art.weather',''' var menu = me<0
 var between=damage.between if not menu and damage.last_clock==sim.clock else 0.
 forest_art.weather'''),('''   var phase=sim.clock*1.67+b.id
   goal.y=.081*sin(phase)
   n.rotation.z=.045*sin(phase*.8)
   n.rotation.x=.027*cos(phase)''','''   goal.y=preload("res://ship_model.gd").sail(n,b,sim.clock+between,dt)'''),('  n.position=goal if b.k=="whelp" else n.position.lerp(goal,1.-exp(-18.*dt))','''  n.position=n.position.lerp(goal,1.-exp((-32. if b.k=="whelp" else -18.)*dt))'''),('   var mouth=n.pose(sim,b,dt)','   var mouth=n.pose(sim,b,dt,between)'),('n.get_meta("martial").update(n,b,sim.clock)','n.get_meta("martial").update(n,b,sim.clock,between)'))
edit("warrior_visual.gd",('func update(actor,b,now):','func update(actor,b,now,between=0.):'),('  var t=W.DANCE-(b.dance_until-now)','  var t=clampf(W.DANCE-(b.dance_until-now)+between,0.,W.DANCE)'))
edit('test_graphics.gd',(' for ship in [hull,second,escort]: ship.free()',''' var vessel={p=Vector2(3.,-5.),face=0.}
 var crest=ShipModel.sail(hull,vessel,20.,.1)
 var adjacent=ShipModel.sail(second,vessel,20.,.1)
 check(is_equal_approx(crest,adjacent) and hull.rotation.is_equal_approx(second.rotation),"Adjacent hulls follow the same swell")
 vessel.face=1.2
 ShipModel.sail(escort,vessel,20.,.1)
 check(escort.rotation.z<hull.rotation.z-.02,"A turning hull banks into the change of course")
 for ship in [hull,second,escort]: ship.free()
 var flyer=world.Veyra.new()
 world.add_child(flyer)
 flyer.assemble(world,true)
 var young={id=256,phase=1.2,wait=1.,hit=0.,face=1.}
 flyer.pose(m,young)
 var first=flyer.wings[0].rotation.z
 flyer.pose(m,young,.033,.033)
 check(absf(flyer.wings[0].rotation.z-first)>.001 and flyer.body.rotation.z<0.,"Hatchling banks and beats its wings between updates")
 young.wait=1.6
 flyer.pose(m,young)
 check(flyer.jaw.rotation.x>.32,"Hatchling opens its mouth as it attacks")
 flyer.free()'''))
