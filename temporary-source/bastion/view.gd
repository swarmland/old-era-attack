extends SceneTree
var g
func _initialize(): play.call_deferred()
func shot(key,point,offset):
 for i in 5:
  g.camera(.016)
  var cam=g.world.cam
  if offset!=Vector3.ZERO:
   cam.projection=Camera3D.PROJECTION_PERSPECTIVE
   cam.fov=42.
   cam.position=point+offset
   cam.look_at(point)
  g.world.render(g.sim,3,.016)
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/bastion/"+OS.get_cmdline_user_args()[0]+key+".png")
func play():
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 g.hud.visible=false
 g.set_graphics(3)
 var a=g.sim.u.values().filter(func(b):return b.k=="tower" and b.t==0 and not b.has("gate"))[0]
 var point=g.world.pos(a.p,2.6)
 print(a.p)
 await shot("overview",Vector3.ZERO,Vector3.ZERO)
 var pond=g.sim.u.values().filter(func(b):return b.k=="water" and not b.rich)[0]
 var lake=g.world.pos(pond.p,.18)
 await shot("spring",lake,Vector3(1,3.7,3.9))
 await shot("water",lake,Vector3(-3,1.7,3.6))
 await shot("tower",point,Vector3(7,3.3,6))
 await shot("deck",point+Vector3.UP*1.1,Vector3(1,4,2.4))
 var gate=g.sim.u.values().filter(func(b):return b.k=="tower" and b.t==0 and b.has("gate"))[0]
 await shot("gate",g.world.pos(gate.p,2.6),Vector3(9,3,4))
 g.set_graphics(0)
 await shot("low",point,Vector3(7,3.3,6))
 g.queue_free()
 await process_frame
 quit()
