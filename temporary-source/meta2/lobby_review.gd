extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start("solo",false)
 g.mode="host"
 g.open_lobby()
 g.lobby.endpoint="192.0.2.42"
 g.share_address.text=g.lobby.endpoint
 for id in [2,4,7]: g.sim.Bots.handoff(g.sim,id,true)
 for i in 14: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.tmp/meta2/private.png")
 quit()
