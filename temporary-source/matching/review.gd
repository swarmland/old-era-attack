extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.mode="connecting"
 g.matcher.requested=true
 g.pick=2
 g.seat_board(PackedInt32Array([-2,-3,-1,-2,-1,-2,-1,-1]),true,60,false)
 for i in 12: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.tmp/matching/picker.png")
 quit()
