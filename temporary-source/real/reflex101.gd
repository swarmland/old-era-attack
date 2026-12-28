extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 var world=game.world
 for kind in ["soldier","archer"]:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,kind+"0",15)
  var model=actor.champion_rig
  var rig=model.rig
  for pace in [0.,.57,1.]:
   var drift=0.
   var jump=0.
   var angle=0.
   var n=0
   actor.pace=pace
   for step in 36:
    actor.phase=step*TAU/36.
    actor.startle=0.
    model.animate(actor,null,0.)
    var base=[]
    var knees=[]
    for limb in ["Left","Right"]:
     base.append(rig.get_bone_global_pose(model.bones[limb+"Foot"]))
     knees.append(rig.get_bone_global_pose(model.bones[limb+"Leg"]).origin)
    for amount in [.002,.125,.5,.875,1.]:
     actor.startle=amount
     model.animate(actor,null,0.)
     for i in 2:
      var limb=["Left","Right"][i]
      var foot=rig.get_bone_global_pose(model.bones[limb+"Foot"])
      var knee=rig.get_bone_global_pose(model.bones[limb+"Leg"]).origin
      if amount==.002: jump=maxf(jump,knee.distance_to(knees[i]))
      drift=maxf(drift,foot.origin.distance_to(base[i].origin))
      angle=maxf(angle,base[i].basis.get_rotation_quaternion().angle_to(foot.basis.get_rotation_quaternion()))
      n+=1
   print(kind," pace ",pace," samples ",n," foot drift ",drift," tilt ",angle," knee onset ",jump)
  actor.free()
 game.queue_free()
 await process_frame
 quit()
