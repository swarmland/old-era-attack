extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=0
 g.start("solo")
 g.sim.clock=3.
 g.issue(14)
 g.roster=true
 for i in 8:
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/roster.png")
 g.queue_free()
 await create_timer(.2).timeout
 quit()
