extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var w=preload("res://world.gd").new()
 root.add_child(w)
 for key in ["shooter0","warrior0","shooter2","shooter4","sun_knight0","archon0"]:
  var a=w.Gait.new()
  w.add_child(a)
  a.assemble(w,key,0)
  var c=a.champion_rig
  var r=c.rig
  var u={k=key.left(-1),wait=0.,hit=0.,weapon=0}
  for j in 180001:
   u.wait=.4 if j%71==0 else 0.
   if u.k=="shooter": u.weapon=(j/250)%9
   a.pose(u,Vector3(.06,0.,.025),.016,null)
   if u.k in ["warrior","sun_knight"] and j%600<300:
    c.reach("Right",Vector3(-1.4,1.04,0))
    c.reach("Left",Vector3(1.4,1.04,0))
   if j%10000==0:
    var size=0.
    var length=0.
    for i in r.get_bone_count():
     var b=r.get_bone_global_pose(i)
     size=maxf(size,b.basis.get_scale().length())
     length=maxf(length,b.origin.length())
    print(key," ",j," ",size," ",length," ",r.get_bone_pose_scale(c.bones.RightArm)," ",r.get_bone_pose_position(c.bones.RightArm))
    if size>8: break
  a.queue_free()
  await process_frame
 w.queue_free()
 await process_frame
 quit()
