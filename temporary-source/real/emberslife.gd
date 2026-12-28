extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 g.hud.queue_redraw()
 print("DRAW ",key)
 await RenderingServer.frame_post_draw
 JavaScriptBridge.get_interface("window").snap(key,Marshalls.raw_to_base64(get_viewport().get_texture().get_image().save_png_to_buffer()))
 await get_tree().process_frame
func play():
 g=load("res://main.tscn").instantiate()
 add_child(g)
 print("READY")
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.graphics_notice=0
 for role in [1,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  var p=Vector2(18.,7.)
  var origin=p+Vector2(-4.6,0.) if role==1 else p+Vector2(1.55,3.7)
  m.u[g.me].p=origin
  m.u[g.me].goal=origin
  g.pitch=-.43 if role==1 else -.21
  g.yaw=-PI*.5
  g.focus=p
  g.zoom=26.
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  var fx=g.world.impacts
  var name="first" if role==1 else "army"
  await snap(name+"start")
  m.fx(p,p,Color.ORANGE,2.5)
  var times={2:"hot",7:"cooling",16:"cold",25:"clear"}
  for tick in range(1,501):
   m.clock+=.05
   g.world.render(m,g.me,.05)
   m.effects.clear()
   if tick%20==0 and times.has(tick/20):
    print("LIFE ",name," ",tick/20," ",fx.scars.size()," ",fx.clods.visible_instance_count," ",fx.bowls," ",fx.terrain_heat.x)
    await snap(name+times[tick/20])
   elif tick%40==0: await get_tree().process_frame
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
