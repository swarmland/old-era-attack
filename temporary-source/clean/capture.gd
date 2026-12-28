extends SceneTree
var g
var dest
func _initialize(): run.call_deferred()
func shot(key):
 g.hud.queue_redraw()
 await process_frame
 RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png(dest+key+".png")
func run():
 dest="res://.tmp/clean/"+OS.get_cmdline_user_args()[0]+"/"
 RenderingServer.render_loop_enabled=false
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for role in 4:
  g.reset()
  g.pick=role
  g.choose_lineage(0)
  g.start("solo",false)
  g.graphics_notice=0
  for i in 5:
   g._process(.05)
   await process_frame
  await shot(str(role))
  g.world.visible=false
  await shot("ui"+str(role))
  g.hud.visible=false
  await shot("bg"+str(role))
  g.world.visible=true
  g.hud.visible=true
  if role==2:
   g.hud.art.symbols.texture.get_image().save_png(dest+"symbols.png")
   g.sim.u[g.me].cd[1]=4.2
   g.sim.u[g.me].mana=5.
   await shot("wizard_cd")
  if role==3:
   g.sim.crowns[0].fort.age=2
   await shot("steel")
   g.squad_ui.next_worker(g)
   await shot("worker")
 g.queue_free()
 await process_frame
 quit()
