extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 var hero
 for i in 210:
  if i in [0,96]:
   if i: g.reset()
   g.start("solo",false)
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
   hero=g.sim.u[2]
   hero.p=Vector2(-11.,-.3) if i==0 else Vector2(-6.,-6.)
  var bridge=i<96
  g.yaw=-PI*.5
  g.pitch=-.31 if bridge else -.41
  if i==54: g.issue(1)
  if i==174: g.issue(0,hero.p)
  if i%3!=0:
   g.apply_controls(2,Vector2.RIGHT if i<164 else Vector2.ZERO,Vector3.RIGHT,false)
   g.sim.tick(.05)
  g.camera(1./30.)
  if not bridge:
   var t=(i-96)/114.
   var pos=g.world.pos(hero.p)
   var cam=g.world.cam
   cam.position=pos+Vector3(-5.5*cos(t*1.69),3.4-t*1.22,5.5*sin(t*1.69))
   cam.look_at(pos+Vector3(.68,1.36,0))
   cam.fov=61
  g.world.showcase(-1,0,0,2)
  g.world.render(g.sim,2,1./30.)
  g.hud.queue_redraw()
  await RenderingServer.frame_post_draw
  if i%30==0: print(i," ",hero.p," ",hero.hp," ",g.world.ripples.size())
  root.get_texture().get_image().save_jpg("res://.tmp/motion/%04d.jpg"%i,.96)
 g.queue_free()
 await process_frame
 quit()
