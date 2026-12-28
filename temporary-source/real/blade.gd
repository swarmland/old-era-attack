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
 b.face=PI*.5
 var events={11:"idle",12:"start",16:"wind",22:"contact",41:"follow",77:"recover"}
 for j in 78:
  if j==12: b.wait=.78
  m.clock+=1./120.
  g.camera(1./120.)
  var cam=g.world.cam
  var aim=Vector3(p.x+.32,1.32,p.y)
  cam.position=aim+Vector3(2.7,.72,4.9)
  cam.fov=40.
  cam.look_at(aim)
  g.world.render(m,g.me,1./120.)
  m.effects.clear()
  if j in events:
   var actor=g.world.models[b.id]
   print("POSE ",events[j]," ",actor.action," ",actor.windup," ",actor.strike)
   await snap(events[j])
 g.queue_free()
 for i in 3:
  await get_tree().process_frame
  await RenderingServer.frame_post_draw
 get_tree().quit()
