extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=3
 g.choose_lineage(0)
 g.start("solo",false)
 g.address.hide()
 var m=g.sim
 g.world.showcase(-1,0,0.,0)
 var p=Vector2(-64,14)
 g.focus=p
 g.zoom=27.
 m.spawn("settlement",0,p+Vector2(-6,-3))
 m.banks[0]=[250,280,120,90]
 for j in 2:
  var w=m.spawn("villager",0,p+Vector2(1+j*1.7,2))
  g.squad_ui.ids.append(w.id)
  m.spawn("soldier",0,p+Vector2(-3+j*1.5,5))
 g._unit_command(g.RTS.BUILD,p+Vector2(3,-2),-1,m.Production.FARM)
 for i in 38:
  for id in g.squad_ui.ids: m.tick_unit(m.u[id],.05)
 for j in 6:
  g.camera(.016)
  g.world.render(m,3,.05)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/kingreview.png")
 quit()
