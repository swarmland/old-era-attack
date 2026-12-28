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
 root.get_texture().get_image().save_png("res://.tmp/dock/"+key+".png")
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
 var h=g.hud
 await shot("base")
 for i in [1,2,3]:
  h.sidebar_click(h.tools.tab(h,i).get_center(),3)
  await shot(str(i))
 h.tools.page=0
 g.squad_ui.select(g,PackedInt32Array([10,13]),false)
 await shot("worker")
 h.city.toggle(g)
 await shot("city")
 h.city.siege_open=true
 await shot("siege")
 g.queue_free()
 await process_frame
 quit()
