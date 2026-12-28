extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=2
 g.start("solo",false)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 var hero=g.sim.u[2]
 hero.p=Vector2(-9.,-.4)
 g.pitch=-.31
 var input=InputEventKey.new()
 input.keycode=KEY_W
 input.pressed=true
 Input.parse_input_event(input)
 Input.flush_buffered_events()
 for i in 199:
  if i==93:
   g.reset()
   g.start("solo",false)
   hero=g.sim.u[2]
   hero.p=Vector2(-6.,-6.)
   g.pitch=-.4
  g.pitch=-.33 if i<93 else -.425
  g.yaw=-PI*.5
  if i==48: g.issue(1)
  if i==157:
   input.pressed=false
   Input.parse_input_event(input)
   Input.flush_buffered_events()
  if i==167: g.issue(0,hero.p)
  g._process(1./30.)
  await RenderingServer.frame_post_draw
  if i%30==0: print(i," ",hero.p," ",g.world.ripples.size())
  root.get_texture().get_image().save_jpg("res://.tmp/motion/%04d.jpg"%i,.96)
 g.queue_free()
 await process_frame
 quit()
