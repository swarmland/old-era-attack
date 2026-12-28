extends SceneTree
func _initialize(): play.call_deferred()
func play():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=0
 g.start("solo",false)
 g.lens=load("res://.tmp/real/finalBase307/camera_motion.gd").new()
 var site=Vector2(33.,-2.)
 g.sim.u[0].p=site
 g.sim.u[0].goal=site
 g.focus=site
 var cam=g.world.cam
 var size=cam.get_viewport().get_visible_rect().size
 for i in 60: g.camera(1./60.)
 var base=cam.rotation.x
 for offset in [Vector2(1.,-4.),Vector2(-3.,1.5),Vector2(0.,0.),Vector2(0.,-7.)]:
  g.sim.crowns[0].summit={p=site+offset,ends=30.}
  var delta=0.
  for i in 75:
   var prev=cam.rotation.x
   g.camera(1./60.)
   delta=maxf(delta,absf(cam.rotation.x-prev))
  var lo=1.
  var hi=0.
  var count=0
  for i in 16:
   var p=site+Vector2((1. if i%2 else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   var foot=Vector3(p.x,g.sim.Arcana.elevation(g.sim.crowns,p),p.y)
   var head=foot+Vector3.UP*(2.65 if i<8 else 1.83)
   var top=cam.unproject_position(head).y/size.y
   var bottom=cam.unproject_position(foot).y/size.y
   lo=minf(top,lo)
   hi=maxf(hi,bottom)
   if top>.01 and bottom<.99: count+=1
  print("VIEW ",offset," visible ",count," pitch ",-rad_to_deg(cam.rotation.x)," max_step ",rad_to_deg(delta)," top ",lo," bottom ",hi)
  g.sim.crowns[0].erase("summit")
  for i in 60: g.camera(1./60.)
  print("REST ",absf(base-cam.rotation.x))
 g.queue_free()
 for i in 3: await process_frame
 quit()
