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
 g.hud.city.opened=true
 var m=g.sim
 var f=m.crowns[0].fort
 g.focus=m.u[3].p
 await shot("early")
 for k in ["armory","academy","cavalry","archer","scout"]:
  m.spawn(k,0,m.Fort.point(0,77+randf()*15,15))
 f.age=2
 f.picks=[0,3]
 f.held=2
 f.study=2498
 f.supply=3521
 for b in m.u.values():
  if b.get("rich",false) and f.sites.size()<2: f.sites[b.id]=true
  if b.k in m.SITES and b.p.distance_to(m.u[3].p)<26.:
   b.stock=0
   b.ready_at=m.clock+17
 m.crowns[0].town.food=3
 await shot("late")
 f.study=m.Fort.RESEARCH
 f.supply=m.Fort.LOADS
 m.u[0].level=7
 m.u[2].level=6
 f.ready=true
 f.next_engine=m.clock+43
 m.crowns[0].town.food=48
 m.banks[0]=[1850,1240,780,55]
 await shot("ready")
 var ui=g.hud.city.investments
 ui.active=true
 ui.click(g.hud,g.hud.city.panel(g.hud),ui.card(g.hud.city.panel(g.hud),4).get_center())
 await shot("invest")
 ui.reset()
 g.hud.compact=false
 await shot("full")
 g.hud.compact=true
 g.hud.city.opened=false
 await shot("closed")
 g.queue_free()
 await process_frame
 quit()
