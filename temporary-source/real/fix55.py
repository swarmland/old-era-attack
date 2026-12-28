exec(open('.tmp/real/change54.py').read().split("edit('world.gd'")[0])
edit('formation.gd',('var stride_contact=false','var stride_contact=false\nvar fallen_mounts=[]'),
(' var chest=mount.transform*Vector3.UP*1.14',''' var chest=mount.transform*(Vector3.UP*1.14)
 if chest.y<1.:
  var center=actor.transform*chest
  var axis=actor.basis.z*.64
  fallen_mounts.append([center-axis,center+axis,1.-smoothstep(.36,1.,chest.y)])'''),
(' contact_count=0\n hoof_count=0',' contact_count=0\n hoof_count=0\n fallen_mounts.clear()'),
('# Close mounts share', '''# Keep the cosmetic sidestep independent of navigation and stride distance.
# Move sideways around the nearest fallen barrel, never stack impulses.
func avoid_mount(actor,terrain,dt):
 if fallen_mounts.is_empty() and actor.sidestep==Vector3.ZERO: return
 var target=Vector3.ZERO
 var nearest=1.12
 for body in fallen_mounts:
  var p=actor.position
  if p.distance_squared_to(body[0])>7.: continue
  p.y=body[0].y
  var delta=p-Geometry3D.get_closest_point_to_segment(p,body[0],body[1])
  var distance=delta.length()
  if distance>=nearest: continue
  nearest=distance
  if distance<.06 or actor.sidestep.dot(delta)<-.002:
   delta=actor.sidestep if actor.sidestep.length_squared()>.001 else actor.basis.x
  target=delta.normalized()*minf(.81,1.12-distance)*body[2]
 actor.sidestep=actor.sidestep.move_toward(target,dt*3.45)
 var shift=actor.sidestep
 if terrain.crowns:
  var start=Vector2(actor.position.x,actor.position.z)
  shift.y=terrain.height(start+Vector2(shift.x,shift.z))-terrain.height(start)
 actor.stumble+=shift
 actor.position+=shift

# Close mounts share'''))
edit('gait.gd',('var stumble=Vector3.ZERO','var stumble=Vector3.ZERO\nvar sidestep=Vector3.ZERO'))
edit('world.gd',('    n.catch_weight(arcana,mounted)\n    formation.contact','    n.catch_weight(arcana,mounted)\n    if not mounted: formation.avoid_mount(n,arcana,dt)\n    formation.contact'))
edit('formation.gd',(' if terrain: actor.catch_weight(terrain,unit.k in ["cavalry","scout"])',''' if terrain:
  var mounted=unit.k in ["cavalry","scout"]
  actor.catch_weight(terrain,mounted)
  if not mounted: avoid_mount(actor,terrain,dt)'''))
edit('impacts.gd',('  var intensity=1.-smoothstep(.38,1.,e.time)','''  var intensity=1.-smoothstep(.38,1.,e.time)
  if e.style==Style.FIRE:
   # Spread damage through the ground over the first quarter second.
   radius*=lerpf(.16,1.,smoothstep(.0,.27,e.time/e.rate))'''))
edit('ejecta.gdshader',('  float t=min(1.,seconds/(.37+.55*layer));','''  float t=clamp((seconds-.12*salt)/(.32+.55*layer),0.,1.);'''),('  vec2 origin=UV*t;','''  vec2 origin=UV*t*(1.+.33*salt*(1.-t));'''),('  VERTEX.y=(VERTEX.y*.59+(.53+.78*layer)*t*(1.-t))*settle-.02;','''  VERTEX.y=(VERTEX.y*.59+(.41+.58*layer+.56*salt)*t*(1.-t))*settle-.02;
  VERTEX.y-=.16*(1.-smoothstep(.0,.09,t));'''))
edit('lingering.gdshader',('  float t=clamp(age/(.067+.093*scatter),0.,1.);','''  float delay=.032*fract(layer*.382+seed);
  float t=clamp((age-delay)/(.067+.093*scatter),0.,1.);'''),('  float width=min(size,3.)*(.015+.021*fract(layer*.4142));','  float width=min(size,3.)*(.009+.014*fract(layer*.4142))*smoothstep(.0,.11,t);'))
edit('arcana_art.gd',('  if world.detail==3 and world.in_sight(Vector2(pos.x,pos.z)):\n   firelights.append(pos)',''' if world.detail==3:
  for key in [4,5]:
   if not spheres.has(key) or not spheres[key].visible: continue
   var point=spheres[key].position
   if world.in_sight(Vector2(point.x,point.z)): firelights.append(point)'''))
