extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=0
 game.start("solo",false)
 var world=game.world
 var slope=world.arcana
 slope.crowns=[{summit={p=Vector2.ZERO}}]
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",9)
 var mount=actor.champion_rig.steed
 actor.pose({k="cavalry",hit=0.,wait=0.},Vector3.ZERO,.016,null)
 var heights=[]
 for id in mount.hooves: heights.append((mount.rig.global_transform*mount.rig.get_bone_global_pose(id).origin).y)
 print("hoof baselines ",heights)
 var rig=mount.rig
 for active in [false,true]:
  var error=[]
  var embedded=0
  var high=0
  for j in 120:
   var ray=Vector2.from_angle(j*TAU/120.)
   for r in [3.,5.1,6.3,7.2,8.,9.4]:
    var p=ray*r
    actor.position=Vector3(p.x,0.,p.y)
    actor.rotation=Vector3(0.,j*.401,0.)
    slope.show_fragments=active
    world.formation.align_mount(actor,slope)
    mount.trot(actor,null)
    mount.plant(actor,slope)
    slope.show_fragments=true
    for i in 4:
     var pt=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i]).origin
     var gap=pt.y-slope.support(Vector2(pt.x,pt.z))-heights[i]
     if gap<-.05: embedded+=1
     if gap>.05: high+=1
     error.append(absf(gap))
  error.sort()
  print("support ",active," samples ",error.size()," embedded ",embedded," high ",high," p95 ",error[2736]," max ",error.back())
 game.free()
 quit()
