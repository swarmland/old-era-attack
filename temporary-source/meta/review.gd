extends "res://test_menu.gd"
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await refresh()
 g.pick=3
 g.start("solo")
 var p=Vector2(3,-24)
 g.sim.u[4].p=p
 g.sim.u[6].p=p
 var scout=g.sim.spawn("scout",0,p)
 for k in ["stable","armory","siege"]: g.sim.spawn(k,1,p)
 await refresh()
 g.set_roster(true)
 for i in 6: await process_frame
 scout.hp=0
 g.sim.clock+=7
 await refresh()
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 img.resize(1080,675)
 img.save_png("res://.tmp/meta/roster.png")
 quit()
