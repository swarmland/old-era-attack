extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=1
 g.start("solo",false)
 g.sim.u[1].gold=700
 g.set_build(true)
 for i in 20: await process_frame
 root.get_texture().get_image().save_png("res://.tmp/armor/shop.png")
 root.get_texture().get_image().save_webp("res://art/armory/armory.webp",false,.95)
 quit()
