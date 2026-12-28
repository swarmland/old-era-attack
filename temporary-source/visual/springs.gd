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
 root.get_texture().get_image().save_webp("res://art/archipelago/water.webp",true,.95)
 root.get_texture().get_image().save_png("res://.tmp/springs/"+key+".png")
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
 var site=m.Vale.closest(m,m.Vale.EXTRA_SPRINGS[0])
 for id in site.guards: m.u[id].hp=0
 m.command(3,m.Cmd.GATHER,site.p)
 for i in 1000:
  m.navigation.begin_turn()
  m.clock+=.05
  for id in [10,13]: m.tick_unit(m.u[id],.05)
  if i%20==0: m.Pop.update(m,0)
 m.Fort.develop(m,0)
 g.set_map(true)
 g.hud.atlas.water_view=true
 await shot("water")
 g.queue_free()
 await process_frame
 quit()
