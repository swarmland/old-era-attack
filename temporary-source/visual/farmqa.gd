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
 root.get_texture().get_image().save_png("res://.tmp/farm/"+key+".png")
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
 var p=m.Fort.point(0,85,18)
 g.focus=p+Vector2(6,-3)
 m.Pop.update(m,0)
 m.spawn("farm",0,p)
 m.Pop.update(m,0)
 await shot("paused")
 for b in m.u.values():
  if b.k=="water" and b.rich:
   m.Fort.harvest(m,m.u[10],b,10)
   break
 m.spawn("villager",0,p+Vector2.RIGHT*3)
 m.Pop.update(m,0)
 await shot("working")
 g.queue_free()
 await process_frame
 quit()
