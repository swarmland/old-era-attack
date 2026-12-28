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
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  seed(761)
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  var p=Vector2(35.,0.)
  g.pitch=-.185
  g.yaw=-PI*.5
  g.focus=p
  g.zoom=18.
  m.u[1].p=p+Vector2(-7.,0.)
  m.u[1].goal=m.u[1].p
  m.u[2].p=p+Vector2(-3.6,-.5)
  m.u[2].goal=m.u[2].p
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  m.fx(p,p,Color.ORANGE,2.5)
  for i in 161:
   m.clock+=.04
   g.world.render(m,g.me,.04)
   m.effects.clear()
   if i in [9,48,160]:
    var age={9:"burst",48:"hot",160:"cold"}[i]
    print("FX ",role," ",age," ",g.world.impacts.scars.size()," ",g.world.impacts.clods.visible_instance_count)
    await snap(["","first","hero","army"][role]+age)
 g.queue_free()
 for i in 3: await get_tree().process_frame
 get_tree().quit()
