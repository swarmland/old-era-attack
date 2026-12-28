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
 var c=actor.champion_rig
 var rig=c.rig
 var u={k="cavalry",wait=0.,hit=0.}
 for grade in [-.5,0.,.5]:
  actor.rotation=Vector3(grade,0.,0.)
  actor.initialized=true
  var prev=[]
  for j in 76:
   u.wait=1. if j==2 else 0.
   actor.update_action(u,1./120.,-1.)
   c.animate(actor,null,0.)
   var poses=[]
   for i in 2:
    var prop=c.equipment[i]
    var point=prop.global_position
    poses.append(point)
    poses.append(point+prop.global_basis.y*(.9 if i==0 else .36))
    if i==0 and j in [1,2,6,12,35]: print("TIP ",grade," ",j," ",actor.reverse," ",actor.to_local(point)," ",actor.to_local(poses.back())," SHIELD ",actor.to_local(c.equipment[1].global_position)," HIPS ",actor.to_local(rig.global_transform*rig.get_bone_global_pose(c.bones.Hips).origin))
   if prev:
    var shifts=[]
    for idx in 4: shifts.append(poses[idx].distance_to(prev[idx]))
    print("HANDS ",grade," ",j," ",shifts," ",actor.strike)
   prev=poses
 game.queue_free()
 await process_frame
 quit()
