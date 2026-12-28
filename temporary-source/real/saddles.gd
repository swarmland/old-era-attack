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
 g.pick=2
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)
 var m=g.sim
 var p=Vector2(33.,-2.)
 g.hud.visible=false
 m.u[g.me].p=p+Vector2(-5.,1.)
 m.u[g.me].goal=m.u[g.me].p
 var b=m.spawn("cavalry",0,p)
 b.goal=p
 for name in ["level","climb","descent","cross","front","rear"]:
  if name in ["front","rear"]: m.crowns[0].erase("summit")
  elif name!="level":
   var offset=Vector2(4.8,.2) if name=="climb" else Vector2(-4.8,.2)
   if name=="cross": offset=Vector2(.2,-4.8)
   m.crowns[0].summit={p=p+offset,ends=30.}
  b.face=PI*.5
  for j in 12:
   g.camera(.016)
   var cam=g.world.cam
   var aim=Vector3(p.x,m.Arcana.elevation(m.crowns,p)+1.23,p.y)
   cam.position=aim+Vector3(.15,.26,5.75)
   if name=="front": cam.position=aim+Vector3(4.98,.21,-2.95)
   if name=="rear": cam.position=aim+Vector3(-4.89,.42,3.2)
   cam.fov=40.
   cam.look_at(aim)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  await snap(name)
 g.queue_free()
 for i in 3:
  await get_tree().process_frame
  await RenderingServer.frame_post_draw
 get_tree().quit()
