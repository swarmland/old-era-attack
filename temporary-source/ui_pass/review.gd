extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for i in [-1,0,1,2,3]:
  g.reset()
  if i>=0:
   g.pick=i
   g.start("solo")
  for mini in [false,true]:
   if i<0 and mini: continue
   g.hud.compact=mini
   for j in 3: await process_frame
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.resize(1080,675)
   img.save_png("res://.tmp/ui_pass/%d-%s.png"%[i,str(mini)])
 g.set_options(true)
 for j in 3: await process_frame
 await RenderingServer.frame_post_draw
 var pause=root.get_texture().get_image()
 pause.resize(1080,675)
 pause.save_png("res://.tmp/ui_pass/pause.png")
 quit()
