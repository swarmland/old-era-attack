extends SceneTree
var g
func _initialize(): play.call_deferred()
func shot(key):
 for i in 4:
  g.camera(.016)
  g.world.render(g.sim,3,.016)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/crew/"+key+".png")
func play():
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 g.address.visible=false
 g.graphics_notice=0
 var m=g.sim
 var p=m.Fort.point(0,82,-18)
 g.focus=p
 g.zoom=19.
 var t=m.spawn("tower",0,p+Vector2.LEFT*4)
 m.Garrison.station(m,t,m.spawn("archer",0,t.p))
 m.spawn("tower",0,p+Vector2.RIGHT*4)
 await shot("post")
 g.queue_free()
 await process_frame
 quit()
