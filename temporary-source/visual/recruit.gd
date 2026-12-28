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
 root.get_texture().get_image().save_png("res://.tmp/recruit/"+key+".png")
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
 var spring=m.u.values().filter(func(b):return b.k=="water" and b.rich)[0]
 m.Fort.harvest(m,m.u[10],spring,12)
 for i in 2:
  var w=m.spawn("villager",0,spring.p)
  w.job=spring.id
  w.manual=true
 m.Pop.update(m,0)
 g.hud.city.opened=true
 await shot("city")
 g.hud.city.opened=false
 g.set_map(true)
 g.hud.atlas.water_view=true
 await shot("water")
 g.queue_free()
 await process_frame
 quit()
