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
 for slope in [-.6,-.3,.0,.3,.6]:
  for bank in [-.29,0.,.29]:
   actor.rotation=Vector3(slope,0.,bank)
   c.animate(actor,null,0.)
   var hip=rig.global_transform*rig.get_bone_global_pose(c.bones.Hips).origin
   var head=rig.global_transform*rig.get_bone_global_pose(c.bones.Head)
   var pitch=atan2(head.origin.z-hip.z,head.origin.y-hip.y)
   var roll=atan2(hip.x-head.origin.x,head.origin.y-hip.y)
   var gaze=(head.basis*c.bind.Head.transposed()).orthonormalized().get_euler()
   print("SADDLE ",slope," ",bank," body ",Vector2(pitch,roll)," head ",gaze)
 game.queue_free()
 await process_frame
 quit()
