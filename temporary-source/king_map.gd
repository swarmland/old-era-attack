extends SceneTree
func _initialize(): capture.call_deferred()
func capture():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for i in [3]:
  g.reset()
  g.pick=i
  g.start("solo")
  if i==0:
   for j in 89: g.sim.tick(.05)
   g.sim.effects.clear()
  for big in [false,true]:
   g.set_map(big)
   for j in 8: await process_frame
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.save_png("res://.tmp/map%d%d.png"%[i,int(big)])
 await create_timer(1.).timeout
 quit()
