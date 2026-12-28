extends SceneTree
var g
func _initialize(): run.call_deferred()
func capture(key):
 for i in 4:
  g._process(.016)
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/welcome/"+key+".png")
func run():
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 await capture("start")
 g.pick=3
 g.choose_lineage(1)
 await capture("king")
 g.hud.customizing=true
 await capture("advanced")
 g.pick=2
 g.choose_lineage(1)
 g.hud.lobby_mode=2
 await capture("join")
 g.hud.customizing=false
 g.hud.lobby_mode=1
 g.pick=1
 await capture("host")
 g.queue_free()
 await create_timer(.25).timeout
 quit()
