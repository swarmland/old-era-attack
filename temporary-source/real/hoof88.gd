extends SceneTree
const Slope=preload("res://arcana_art.gd")

var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 var world=game.world
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 check_summit_feet(world,actor,actor.champion_rig.steed)
 game.queue_free()
 quit(int(failed))

func shoe_vertices(mount,surface=0):
 var mesh=mount.body.mesh.surface_get_arrays(surface)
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

func check_summit_feet(world,actor,mount):
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.support_mesh=world.arcana.support_mesh
 var saved=actor.transform
 actor.transform=Transform3D.IDENTITY
 mount.trot(actor,null)
 var rig=mount.rig
 var rest=[]
 for id in mount.hooves: rest.append((rig.global_transform*rig.get_bone_global_pose(id).origin).y)
 var shoes=shoe_vertices(mount)
 var gaps=[]
 var on_rock=0
 var worst=0.
 for j in 40:
  var ray=Vector2.from_angle(j*TAU/40.)
  for r in [3.,5.1,6.3,7.2,8.,9.4]:
   actor.position=Vector3(ray.x*r,0.,ray.y*r)
   actor.rotation=Vector3(0.,j*1.203,0.)
   world.formation.align_mount(actor,terrain)
   mount.trot(actor,null)
   mount.plant(actor,terrain)
   for i in 4:
    var point=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i]).origin
    var p=Vector2(point.x,point.z)
    var floor_y=terrain.support(p)
    if floor_y-terrain.height(p)>.05: on_rock+=1
    worst=maxf(worst,absf(point.y-floor_y-rest[i]))
    gaps.append(sole_gap(rig,shoes[i],terrain))
    if gaps.back()<-.05 or gaps.back()>.05: print("EDGE ",j," ",r," ",i," gap ",gaps.back()," pivot ",point.y-floor_y-rest[i])
 gaps.sort()
 var buried=gaps.filter(func(gap): return gap<-.05).size()
 print("Hoof sole range ",gaps.front()," to ",gaps.back(),", buried beyond 5 cm ",buried," / ",gaps.size())
 check(gaps.size()==960 and gaps.back()<.05,"No stationary shoe floats over 5 cm above the summit")
 check(buried<48 and gaps[480]>-.02,"At least 95 percent of soles avoid deep penetration and the median sinks under 2 cm")
 check(on_rock>60 and worst<.05,"Stationary hooves stay within 5 cm of the stone and earth surface")
 actor.transform=saved
 mount.trot(actor,null)

