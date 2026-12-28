exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit("formation.gd",('func contact(actor,mounted):','''# Sample the two axles of a mount on the actual visible surface. Keep
# riders upright across the slope and limit pitch at the steepest lip.
func align_mount(actor,terrain):
 if terrain.crowns.is_empty():
  if actor.rotation.x!=0.: actor.rotation.x=0.
  return
 var center=Vector2(actor.position.x,actor.position.z)
 var yaw=actor.rotation.y
 var half_stride=Vector2(sin(yaw),cos(yaw))*.63*actor.scale.z
 var front=terrain.height(center+half_stride)
 var rear=terrain.height(center-half_stride)
 actor.rotation.x=clampf(atan2(rear-front,2.*half_stride.length()),-.59,.59)
 actor.position.y=(front+rear)*.5

func contact(actor,mounted):'''))
edit("world.gd",('   if b.k in formation.TROOPS and not b.has("royal"): formation.contact(n,b.k in ["cavalry","scout"])','''   var mounted=b.k in ["cavalry","scout"]
   if mounted: formation.align_mount(n,arcana)
   if b.k in formation.TROOPS and not b.has("royal"): formation.contact(n,mounted)'''))
edit('test_graphics.gd',(' m.crowns[1].erase("summit")',''' var mount=Node3D.new()
 mount.position=Vector3(0,0,5)
 var slope=world.arcana
 slope.crowns=[m.crowns[1]]
 world.formation.align_mount(mount,slope)
 check(mount.rotation.x>.3 and mount.position.y>0.,"Mount pitches down along the visible slope")
 slope.crowns.clear()
 world.formation.align_mount(mount,slope)
 check(is_zero_approx(mount.rotation.x),"Mount returns upright on level ground")
 mount.free()
 m.crowns[1].erase("summit")'''))
