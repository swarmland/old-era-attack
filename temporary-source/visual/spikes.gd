extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var label=OS.get_cmdline_user_args()[0]
 var path="res://.tmp/visual/"+label+"/"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 RenderingServer.render_loop_enabled=false
 var w=preload("res://world.gd").new()
 root.add_child(w)
 w.quality(3)
 w.view_model.visible=false
 w.veil.visible=false
 var a=w.Gait.new()
 w.add_child(a)
 a.assemble(w,"shooter0",0)
 a.position=Vector3(-20.,0.,-.5)
 var cam=w.cam
 cam.fov=42
 var c=a.champion_rig
 var r=c.rig
 var u={k="shooter",wait=0.,hit=0.,weapon=0}
 for j in 60001:
  u.wait=.4 if j%71==0 else 0.
  u.weapon=(j/250)%9
  a.pose(u,Vector3(.06,0.,.025),.016,null)
  if j%5000==0:
   var longest=0.
   var largest=0.
   for i in r.get_bone_count():
    var b=r.get_bone_global_pose(i)
    longest=maxf(longest,b.origin.length())
    largest=maxf(largest,b.basis.get_scale().length())
   print(j," longest ",longest," largest ",largest)
   for angle in 2:
    cam.position=a.position+([Vector3(2.,1.4,3.),Vector3(0.,9.,12.)][angle])
    cam.look_at(a.position+Vector3.UP)
    for x in 2:
     await process_frame
     RenderingServer.force_draw(false)
    root.get_texture().get_image().save_png(path+str(j)+"-"+str(angle)+".png")
   if largest>4000.: break
 w.queue_free()
 await process_frame
 quit()
