extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for t in 2:
  g.reset()
  g.side=t
  g.pick=2
  g.start("solo")
  g.hud.compact=true
  for j in 4:
   g.pitch=-.39-.05*j
   for f in 3: await process_frame
   await RenderingServer.frame_post_draw
   var img=root.get_texture().get_image()
   img.resize(576,360)
   img.save_png("res://.tmp/ui_pass/a%d%d.png"%[t,j])
 quit()
