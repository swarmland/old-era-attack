extends Node3D
var g
func _ready(): run.call_deferred()
func snap(key):
 g.hud.queue_redraw()
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func run():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=role==3
  var m=g.sim
  var end=Vector2(36.,-2.)
  g.focus=end-Vector2(3.,0.)
  g.zoom=22.
  g.pitch=-.1
  g.yaw=-PI*.5-.09
  for id in [1,2,3]:
   m.humans[id]=true
   m.u[id].p=end+[Vector2.ZERO,Vector2(-12.,3.),Vector2(-1.,4.2),Vector2(-9.,5.)][id]
   m.u[id].goal=m.u[id].p
  for i in 8:
   var a=m.spawn("cavalry" if i%2==0 else "soldier",0,end+Vector2(-7.-(i%2)*3.,(i/2-1.5)*1.85))
   g.squad_ui.ids.append(a.id)
  print("ORDER ",g.RTS.order(m,3,g.squad_ui.ids,g.RTS.MOVE,end))
  for id in g.squad_ui.ids: print("FROM ",m.u[id].p," TO ",m.u[id].directive.p)
  for i in 10:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  var times={20:"advance",39:"arrive",75:"rest"}
  for i in range(1,76):
   m.tick(g.TICK_SECONDS)
   g.camera(g.TICK_SECONDS)
   g.world.render(m,g.me,g.TICK_SECONDS)
   m.effects.clear()
   if i in times:
    print("STEP ",i," ",Array(g.squad_ui.ids).map(func(id):return m.u[id].p))
    await snap(["","first","hero","army"][role]+times[i])
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
