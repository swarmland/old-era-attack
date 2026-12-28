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
 root.get_texture().get_image().save_png("res://.tmp/city/"+key+".png")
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
 g.focus=m.Fort.point(0,78)
 await shot("inner")
 g.focus=p+Vector2(-2,3)
 m.banks[0]=[300,500,500,100]
 var w=m.u.values().filter(func(b):return b.t==0 and b.k=="villager")[0]
 w.p=p
 m.RTS.order(m,3,[w.id],m.RTS.WALL,p,-1,m.RTS.Wall.shape(p,p+Vector2.LEFT*14.4))
 for i in 1400:
  if not w.has("directive"): break
  m.navigation.begin_turn()
  m.tick_unit(w,.05)
 await shot("stone")
 g.queue_free()
 await process_frame
 quit()
