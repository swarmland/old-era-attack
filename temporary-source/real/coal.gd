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
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  var p=Vector2(36.,-4.25)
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
  m.fx(p,p,Color.ORANGE,2.5)
  for tick in 61:
   m.clock+=.05
   g.world.render(m,g.me,.05)
   m.effects.clear()
   if tick in [6,34,60]:
    var s=g.world.impacts.scars.back()
    print("MARK ",role," ",m.clock," ",s.pose.origin," ",s.seed," ",s.time," ",g.world.impacts.bowls)
    await snap(["","first","hero","army"][role]+{6:"hit",34:"settle",60:"late"}[tick])
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
