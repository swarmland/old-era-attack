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
 g.pick=1
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)
 g.hud.visible=false
 var m=g.sim
 var a=m.u[g.me]
 var model=g.world.view_model
 var poses=[
  ["shade",Vector2(-20.,-.5),-.085,-PI/2],
  ["sun",Vector2(31.4,-4.25),-.18,-PI/2],
  ["turn",Vector2(31.4,-4.25),-.1,PI*.28],
  ["aim",Vector2(-20.,-.5),-.085,-PI/2],
  ["reload",Vector2(-20.,-.5),-.085,-PI/2],
  ["fire",Vector2(31.4,-4.25),-.18,-PI/2]]
 for pose in poses:
  var key=pose[0]
  a.p=pose[1]
  a.goal=a.p
  g.pitch=pose[2]
  g.yaw=pose[3]
  g.focus=a.p
  a.scope=key=="aim"
  a.loading=g.FPS.RELOAD_TIME[a.weapon]*.61 if key=="reload" else 0.
  m.clock+=1.
  for j in 22:
   if key=="fire" and j==21: a.shot_at=m.clock-.027
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  print("POSE ",key," slot ",model.motion.held," flash ",model.motion.flash," reload ",model.recharge," aim ",model.focus)
  await snap(key)
 g.queue_free()
 for i in 3:
  await get_tree().process_frame
  await RenderingServer.frame_post_draw
 get_tree().quit()
