extends SceneTree
var g
var result=0

func save_frame(key):
 if root.get_texture().get_image().save_png("res://.tmp/pressure/"+key+".png")!=OK:
  push_error("Failed to save "+key)
  result=1

func _initialize(): play.call_deferred()
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g._process(.016)
 g.pick=3
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 g.focus=Vector2(-72.,12.)
 g.zoom=23.
 var m=g.sim
 var f=m.crowns[0].fort
 f.ready=true
 f.study=m.Fort.RESEARCH
 f.age=2
 m.clock=1700.
 m.income=1702.
 m.next_wave=1708.
 m.development=1701.
 for id in [4,5,6]:
  m.u[id].p=Vector2(32.,-12.+id)
 m.spawn("armory",0,Vector2(-82,-18))
 m.spawn("academy",0,Vector2(-86,14))
 f.next_engine=1740.
 for site in m.u.values():
  if site.get("rich",false) and site.p.x<0 and f.sites.size()<3:
   m.Fort.harvest(m,m.u[10],site,10)

 f.opened=1450.
 var gate=m.u[m.crowns[1].fort.gate]
 m.hurt(m.u[0],gate,2000.)
 var engine=m.spawn("siege",0,Vector2(69.,3.))
 engine.job=-2
 engine.cap=m.Fort.engine_health({held=3,opened=1450.},m.clock)
 engine.hp=engine.cap
 g.focus=Vector2(76.,0.)
 g.zoom=26.
 for key in ["siege"]:
  for i in 95:
   m.tick(.05)
   m.effects.clear()
  print("Next hit ",m.Fort.bonus_percent(engine,m.clock))
  for j in 14:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   g.hud.queue_redraw()
   await process_frame
   RenderingServer.force_draw(false)
  save_frame(key)
 g.queue_free()
 await create_timer(.2).timeout
 quit(result)
