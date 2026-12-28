extends SceneTree
func _initialize(): capture.call_deferred()
func capture():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=0
 g.start("solo")
 g.set_process(false)
 var m=g.sim
 g.issue(6)
 for j in 328:
  if j==155: g.issue(10,Vector2(0,-15))
  if j==259: g.issue(2)
  if j==319: g.issue(3)
  m.tick(.05)
  m.effects.clear()
 print("Player ",m.u[0].p," hp ",m.u[0].hp," shrine ",m.shrine)
 g.focus=m.u[0].p
 g.camera(.05)
 g.address.visible=false
 for j in 8:
  g.world.render(m,0,.05)
  g.hud.queue_redraw()
  await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.tmp/shrine.png")
 g.set_map(true)
 g.hud.queue_redraw()
 for j in 3: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.tmp/shrine_map.png")
 quit()
