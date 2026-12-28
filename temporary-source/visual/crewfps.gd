extends SceneTree
var g
func _initialize(): play.call_deferred()
func shot(key):
 for i in 4:
  g.camera(.016)
  g.world.render(g.sim,1,.016)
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
 g.pick=1
 g.start("solo",false)
 g.world.showcase(-1,0,0.,0)
 g.address.visible=false
 g.graphics_notice=0
 var m=g.sim
 var p=m.Fort.point(0,82,-18)
 var a=m.u[1]
 a.p=p+Vector2.LEFT*24
 a.weapon=m.Gear.SNIPER
 a.scope=true
 g.pitch=atan((4.55-m.Shooter.eye(a))/24.)
 var t=m.spawn("tower",1,p)
 t.hp-=10
 m.Garrison.station(m,t,m.spawn("archer",1,t.p))
 await shot("before")
 a.aim=-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z
 a.ammo[a.weapon]=1
 m.shoot(a)
 print("Crew left ",m.Garrison.staffed(t)," hp ",t.hp)
 await shot("after")
 g.queue_free()
 await process_frame
 quit()
