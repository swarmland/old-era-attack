extends SceneTree
const Slope=preload("res://arcana_art.gd")
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 var world=game.world
 var terrain=Slope.new()
 for kind in ["soldier","archer"]:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,kind+"0",14)
  var c=actor.champion_rig
  terrain.crowns=[{summit={p=Vector2.ZERO}}]
  terrain.show_fragments=true
  terrain.support_mesh=world.arcana.support_mesh
  var contact=[[],[]]
  for j in c.mesh.mesh.get_surface_count():
   var shoes=shoe_vertices({body=c.mesh,rig=c.rig,hooves=[c.bones.LeftFoot,c.bones.RightFoot,c.bones.LeftToeBase,c.bones.RightToeBase]},j)
   for i in 4: contact[i%2].append_array(shoes[i])
  for j in 40:
   var ray=Vector2.from_angle(j*TAU/40.)
   for r in [3.,5.1,6.3,7.2,8.,9.4]:
    var p=ray*r
    actor.position=Vector3(p.x,terrain.height(p),p.y)
    actor.rotation=Vector3(0.,j*1.203,0.)
    c.balance_grade(actor,terrain)
    c.animate(actor,null,0.)
    c.follow_ground(actor,terrain)
    for i in 2:
     var gap=sole_gap(c.rig,contact[i],terrain)
     print("BOOT ",kind," ",j," ",r," ",i," ",snappedf(gap,.001))
  actor.free()
 game.queue_free()
 quit()
func shoe_vertices(mount,index_surface):
 var mesh=mount.body.mesh.surface_get_arrays(index_surface)
 var points=mesh[Mesh.ARRAY_VERTEX]
 var bones=mesh[Mesh.ARRAY_BONES]
 var weights=mesh[Mesh.ARRAY_WEIGHTS]
 var stride=int(bones.size()/points.size())
 var skin=mount.body.skin
 var joints=PackedInt32Array()
 for bind in skin.get_bind_count():
  var bone=mount.rig.find_bone(skin.get_bind_name(bind))
  joints.append(bone if bone>=0 else skin.get_bind_bone(bind))
 var shoes=[[],[],[],[]]
 for i in points.size():
  var slot=mount.hooves.find(joints[bones[i*stride]])
  if slot<0: continue
  var influences=[]
  for j in stride:
   var index=i*stride+j
   if weights[index]<.0001: continue
   var bind=bones[index]
   influences.append([joints[bind],skin.get_bind_pose(bind)*points[i],weights[index]])
  shoes[slot].append(influences)
 return shoes

func sole_gap(rig,vertices,terrain):
 var result=INF
 for vertex in vertices:
  var point=Vector3.ZERO
  for influence in vertex:
   point+=(rig.global_transform*rig.get_bone_global_pose(influence[0])*influence[1])*influence[2]
  result=minf(result,point.y-terrain.support(Vector2(point.x,point.z)))
 return result

