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
  var a=g.sim.u[1]
  var p=Vector2(31.4,-4.25)
  a.p=p
  a.goal=p
  a.face=PI*.09
  if role!=1:
   g.sim.u[g.me].p=p+Vector2(1.45,2.)
   g.sim.u[g.me].goal=g.sim.u[g.me].p
  g.pitch=-.18
  g.yaw=-PI/2 if role==1 else 0.
  g.zoom=20.
  g.focus=p
  g.hud.visible=false
  for j in 18:
   g.camera(.016)
   g.world.render(g.sim,g.me,.016)
   g.sim.effects.clear()
  if role==1:
   await snap("lit")
   g.world.sun.visible=false
   await snap("ambient")
   g.world.sun.visible=true
  else:
   var shooter=g.world.models[1]
   var rig=shooter.champion_rig
   print("CARRIED ",role," slot ",rig.held_slot," actual ",rig.equipment[0].mesh==g.world.view_model.carried[4]," visible ",rig.equipment[0].is_visible_in_tree())
   await snap("hero" if role==2 else "army")
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
