extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func play():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)
 g.hud.visible=false
 var m=g.sim
 var p=Vector2(36.,-5.)
 m.u[2].p=p+Vector2(-2.45,1.51)
 m.u[2].goal=m.u[2].p
 var horse=m.spawn("cavalry",1,p)
 horse.hp=85.
 horse.face=-PI*.5
 var soldier=m.spawn("soldier",1,p+Vector2(2.,-1.))
 soldier.face=-PI*.5
 for i in 12:
  g.camera(.016)
  g.world.render(m,g.me,.016)
 var c=g.world.cam
 c.position=g.world.pos(p,3.8)+Vector3(2.6,0.,6.9)
 c.look_at(g.world.pos(p,.89))
 g.world.render(m,g.me,.016)
 m.u[2].ranks[1]=1
 m.command(2,1,horse.p)
 print("caster ",m.u[2].lineage," telegraph ",m.strikes.size())
 for j in 33:
  m.clock+=.02
  m.resolve_strikes()
  if j==32: break
  g.world.render(m,g.me,.02)
  m.effects.clear()
  if j==26: await snap("before")
 # Matched level-ground control. Retain the fall and hit reactions.
 m.effects=m.effects.filter(func(e): return e[2]!=Color.ORANGE)
 print("resolved hp ",horse.hp," soldier ",soldier.hp)
 for i in 100:
  if i>0: m.clock+=.02
  soldier.hit=maxf(0.,soldier.hit-.02)
  g.world.render(m,g.me,.02)
  m.effects.clear()
  if i in [0,7,16,24,35,49,70,99]:
   print("rider time ",m.clock," retained ",g.world.departures.size())
   await snap("ending" if i==99 else "t"+str(i))
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
