extends SceneTree
var g
func _initialize(): run.call_deferred()
func shot(name):
 for i in 4:
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/ui-"+name+".png")
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.pick=3
 g.start("solo",false)
 g.set_map(true)
 g.issue(g.sim.Bots.RALLY,g.sim.shrine.p)
 await create_timer(1.2).timeout
 await shot("rally")
 g.queue_free()
 await create_timer(.2).timeout
 quit()
