extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=0
 g.start("solo",false)
 var m=g.sim
 var p=Vector2(33.,-2.)
 m.u[g.me].p=p
 m.u[g.me].goal=p
 g.focus=p
 var troops=[]
 for i in 16:
  var point=p+Vector2((1. if i%2 else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
  troops.append(m.spawn("cavalry" if i<8 else "soldier",i%2,point))
 var cam=g.world.cam
 var height=cam.get_viewport().get_visible_rect().size.y
 for offset in [Vector2(1.,-4.),Vector2(-3.,1.5),Vector2.ZERO,Vector2(0.,-7.)]:
  m.crowns[0].summit={p=p+offset,ends=30.}
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  var poses=[]
  for b in troops:
   var rig=g.world.models[b.id].champion_rig
   var bones=rig.rig
   var points=[bones.global_transform*bones.get_bone_global_pose(rig.bones.Head).origin+Vector3.UP*.22]
   if rig.steed:
    for i in 4: points.append(rig.steed.sole_centre(rig.steed.rig.global_transform,i))
   else:
    for id in ["LeftFoot","RightFoot"]: points.append(bones.global_transform*bones.get_bone_global_pose(rig.bones[id]).origin-Vector3.UP*.08)
   poses.append(points)
  for build in ["Base307","307","308","309","310","311","312","313","314","315","316"]:
   g.lens=load("res://.tmp/real/final"+build+"/camera_motion.gd").new()
   for j in 12: g.camera(1./60.)
   var count=0
   var lo=1.
   var hi=0.
   for points in poses:
    var inside=true
    for pt in points:
     var uv=cam.unproject_position(pt).y/height
     lo=minf(lo,uv)
     hi=maxf(hi,uv)
     inside=inside and uv>0. and uv<1.
    count+=int(inside)
   print("CAM ",build," ",offset," in ",count," top ",lo," bottom ",hi)
 g.queue_free()
 for i in 3: await process_frame
 quit()
