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
 game.pick=2
 game.start("solo",false)
 var world=game.world
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var mount=actor.champion_rig.steed
 var state={}
 for key in ["rig","body","joints","planted","hooves","rear_pivot","fore_pair","sole_frames"]: state[key]=mount.get(key)
 mount.set_script(load("res://.tmp/real/trace119.gd"))
 for key in state: mount.set(key,state[key])
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.fragments=world.arcana.fragments
 terrain.index_fragments()
 var rig=mount.rig
 var shoes=shoe_vertices(mount)
 var rng=RandomNumberGenerator.new()
 rng.seed=916805
 var gaps=[]
 var elapsed=[]
 var worst=null
 for j in 1500:
  var p=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*10.8
  actor.position=Vector3(p.x,0.,p.y)
  actor.rotation=Vector3(0.,rng.randf()*TAU,0.)
  mount.lead=rng.randf_range(-1.,1.)
  if j not in [354,803,1210]: continue
  actor.pace=0.
  world.formation.align_mount(actor,terrain)
  mount.trot(actor,null)
  var start=Time.get_ticks_usec()
  mount.plant(actor,terrain)
  elapsed.append(Time.get_ticks_usec()-start)
  for i in 4:
   var gap=sole_gap(rig,shoes[i],terrain)
   if not worst or absf(gap)>absf(worst[0]): worst=[gap,p,actor.rotation.y,i,mount.lead]
   if absf(gap)>.04:
    var loc=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i])
    var frame=loc.basis*mount.sole_frames[i]
    var center=loc.origin.y-terrain.support(Vector2(loc.origin.x,loc.origin.z))
    var corner_gap=INF
    for vertex in mount.SOLES[i]:
     var v=loc.origin+frame*vertex
     corner_gap=minf(corner_gap,v.y-terrain.support(Vector2(v.x,v.z)))
    print("OUT ",j," ",i," ",gap," corners ",corner_gap," center ",center)
   gaps.append(gap)
 quit()
 return
 gaps.sort()
 elapsed.sort()
 print("Gaps ",gaps.size()," min ",gaps.front()," 1% ",gaps[60]," median ",gaps[3000]," 99% ",gaps[5940]," max ",gaps.back())
 print("Outliers buried ",gaps.filter(func(d): return d<-.05).size()," floating ",gaps.filter(func(d): return d>.05).size()," worst ",worst)
 print("Plant median us ",elapsed[750]," p95 ",elapsed[1425]," max ",elapsed.back())
 game.queue_free()
 await process_frame
 quit()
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

