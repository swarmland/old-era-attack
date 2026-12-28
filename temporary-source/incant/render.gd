extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.choose_lineage(2)
 g.start("solo",false)
 g.address.visible=false
 g.set_graphics(3)
 g.graphics_notice=0.
 var m=g.sim
 var a=m.u[g.me]
 a.p=m.Fort.point(0,64.,-6.)
 g.yaw=-PI/2
 g.pitch=-.22
 var q=a.p+Vector2(9,0)
 for i in 5:
  g.camera(.033)
  g.world.render(m,g.me,.033)
  await process_frame
 m.command(g.me,3,q)
 for i in 17:
  m.tick(.033)
  g.camera(.033)
  g.preview_spell()
  g.world.render(m,g.me,.033)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/incant/cast.png")
 g.queue_free()
 await process_frame
 quit()
