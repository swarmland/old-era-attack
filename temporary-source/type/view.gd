extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 for i in 5: await process_frame
 var img=root.get_texture().get_image()
 img.resize(864,540)
 img.save_png("res://.tmp/type/menu.png")
 g.pick=1
 g.start("solo",false)
 g.sim.u[1].gold=700
 g.set_build(true)
 for i in 20: await process_frame
 root.get_texture().get_image().save_png("res://.tmp/type/shop.png")
 root.get_texture().get_image().save_webp("res://.tmp/type/shop.webp",false,.95)
 quit()
