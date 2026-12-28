extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.start("solo")
 var chat=g.comms
 chat.receive_text(1,"On my way",false)
 chat.receive_text(2,"I'm covering the north shrine. Can someone defend the palace?",false)
 for i in 12: await process_frame
 chat.wheel=true
 chat.offset=Vector2(120,-120)
 for i in 1: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.tmp/chat.png")
 quit()
