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
 g.pick=0
 g.start("solo")
 g.sim.humans.clear()
 for i in 1250:
  g.sim.tick(.05)
  g.sim.effects.clear()
 g.sim.humans[g.me]=true
 g.set_roster(true)
 await shot("board")
 g.sim.humans.clear()
 for i in 7750:
  g.sim.tick(.05)
  g.sim.effects.clear()
  if g.sim.winner>=0: break
 g.sim.humans[g.me]=true
 await shot("summary")
 g.queue_free()
 await create_timer(.3).timeout
 quit()
