extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 var world=game.world
 for key in ["shooter0","warrior0","wizard0","villager0"]:
  var actor=world.Gait.new()
  world.add_child(actor)
  actor.assemble(world,key,2)
  var m=actor.champion_rig
  var r=m.rig
  var state={k=key.left(-1),wait=0.,hit=0.,weapon=4}
  var foot=m.bones.LeftFoot
  print(key," rest ",r.get_bone_global_rest(foot).origin," hip ",r.get_bone_global_rest(m.bones.Hips).origin," rig ",r.transform)
  for speed in [1.5,4.]:
   var delta=Vector3.BACK*speed/60.
   for i in 45: actor.pose(state,delta,1./60.,null,1.+i/60.)
   var positions=[]
   for i in 12:
    m.stride=i/12.
    m.animate(actor,0.,null,0.)
    var p=r.get_bone_global_pose(foot).origin
    positions.append(Vector2(snappedf(p.z,.001),snappedf(p.y,.001)))
   print("speed ",speed," pace ",actor.pace," ",positions)
  actor.free()
 game.queue_free()
 await process_frame
 quit()
