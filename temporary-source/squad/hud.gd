extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=0
 g.start("solo",false)
 g.address.visible=false
 g.set_graphics(2)
 g.graphics_notice=0.
 var m=g.sim
 var a=m.u[0]
 a.gold=680
 for i in [5,6,7,5]: m.command(0,i,a.p)
 m.clock=5.
 m.Rescue.revive(m,a)
 m.shrine.p=Vector2(-75,0)
 m.shrine.opens=6.
 for i in 6:
  if i==3: g.issue(6,a.p)
  g.camera(.05)
  g.world.render(m,0,.05)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
  if i in [2,5]:
   root.get_texture().get_image().save_png("res://.tmp/squad/shop%d.png"%i)
 print("State ",a.gold," ",m.Tonics.active(a,m.clock))
 quit()
