# Fan-shaped fronds with opposing leaflets. Reuse a single mesh in cells,
# and keep the brush below the smallest units' shoulders.
func undergrowth(world):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_material(material("field"))
 for i in 10:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
  var side=Vector3(-dir.z,0,dir.x)
  var h=rangef(.44,.91)
  var length=rangef(.37,.79)
  var color=Color("4b622f").lerp(Color("a09346"),rng.randf())
  var prev=Vector3.ZERO
  for j in range(1,10):
   var t=j*.105
   var p=dir*length*t+Vector3.UP*h*t*(1.94-1.25*t)
   var span=sin(t*PI)*.15
   var light=color.lerp(Color("c5c56b"),t*.37)
   sprig(s,prev,side*.012,p-prev,Color("384322"),light)
   for sign_side in [-1,1]:
    var tip=side*sign_side*span+dir*.108+Vector3.UP*(.09-.12*t)
    sprig(s,p,dir*.036,tip,color.darkened(.27),light)
   prev=p
 var fern=s.commit()
 var groups={}
 for i in 290:
  var p=Vector3(rangef(-50.,50.),.012,rangef(-28.,28.))
  if i<90:
   p.z=rangef(-28.,28.)
   p.x=Vale.river_x(p.z)+(1. if i%2 else -1.)*rangef(3.17,4.6)
  if absf(p.z)<3.86 or absf(p.x-Vale.river_x(p.z))<3.12: continue
  if absf(absf(p.z)-Vale.trail_z(p.x))<2.58: continue
  if Vector2(absf(p.x)-41.,p.z*.87).length()<10.7: continue
  for j in range(4):
   var q=p+Vector3(rangef(-.65,.65),0,rangef(-.65,.65))
   add_scenery(groups,"fern",q,Vector3.ONE*rangef(.49,1.28),rangef(0,TAU))
 for items in groups.fern.values():
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.mesh=fern
  batch.instance_count=items.size()
  for i in items.size(): batch.set_instance_transform(i,items[i])
  var node=MultiMeshInstance3D.new()
  node.multimesh=batch
  node.visibility_range_end=36.
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  world.grasses.add_child(node)
