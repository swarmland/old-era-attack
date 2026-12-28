extends SceneTree
var g
func _initialize(): run.call_deferred()
func snap(key):
 for i in 4:
  g.camera(.033)
  g.world.render(g.sim,g.me,.033)
  g.hud.queue_redraw()
  await process_frame
  RenderingServer.force_draw(false)
 root.get_texture().get_image().save_png("res://.tmp/fixes/"+key+".png")
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.start("solo",false)
 g.address.visible=false
 g.set_graphics(3)
 g.graphics_notice=0.
 var m=g.sim
 await snap("tide")
 g.begin(6)
 await snap("ember")
 g.begin(1)
 var a=m.u[1]
 var dir=Vector2(-53,48).normalized()
 a.p=Vector2(334,-166)+dir*32.+dir.orthogonal()*4.49
 g.yaw=atan2(-dir.x,-dir.y)
 await snap("bridge")
 a.p=Vector2(-8,0)
 g.yaw=-PI/2
 m.u[2].p=a.p+Vector2(1.18,0.)
 await snap("ally")
 m.u[2].p=m.u[2].home
 var cart=m.spawn("siege",1,Vector2(-2,0))
 cart.job=-2
 cart.face=-.55
 cart.hit=.2
 g.pitch=-.13
 await snap("cart")
 quit()
