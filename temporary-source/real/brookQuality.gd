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
 for role in [1]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  for level in [0,1,2,3]:
   g.set_graphics(level)
   var spot="bend"
   var z=-8. if spot=="bend" else -15.
   var p=Vector2(1.45*sin(.24*z),z)
   if spot=="pool": p=Vector2(-144.,42.)
   var offset=Vector2.ZERO
   if role==1: offset=Vector2(-2.2,1.8) if spot!="pool" else Vector2(-2.5,.7)
   if role==2: offset=Vector2(-1.95,1.35) if spot!="pool" else Vector2(-1.8,1.8)
   m.u[g.me].p=p+offset
   m.u[g.me].goal=m.u[g.me].p
   g.pitch=-.41
   g.yaw=-.99 if spot!="pool" else -1.24
   g.focus=p
   g.zoom=21.
   for j in 16:
    g.camera(.016)
    g.world.render(m,g.me,.016)
   print("VIEW ",role," ",spot," ",g.world.cam.position," ",g.world.cam.rotation," ",g.world.cam.size)
   print("QUALITY ",g.world.detail," daylight ",g.world.daylight.visible," steps ",g.world.daylight.mesh.material.get_shader_parameter("ray_steps"))
   await snap("quality"+str(level))
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
