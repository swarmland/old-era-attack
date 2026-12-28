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
 var shots=[
  ["firstlane",1,Vector2(-20.,-.5),.11,-1.03,33.],
  ["firstwood",1,Vector2(34.,-12.),.29,-.55,33.],
  ["herolane",2,Vector2(-12.,-3.),-.16,-1.25,33.],
  ["herowood",2,Vector2(36.,-12.),-.16,-.61,33.],
  ["armylane",3,Vector2(-14.,-7.),-.1,0.,23.],
  ["armywood",3,Vector2(32.,-11.),-.1,0.,23.]]
 for scene in shots:
  if scene[0]!="firstwood": continue
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false

  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  var shader=g.world.foliage_materials[0].shader
  var old=FileAccess.get_file_as_string("res://previous.gdshader").replace("TIME","2.25")
  var revised=FileAccess.get_file_as_string("res://canopy.gdshader").replace("TIME","2.25")
  var quality=get_viewport().msaa_3d
  print("MSAA ",quality)
  for setting in [quality,Viewport.MSAA_DISABLED]:
   get_viewport().msaa_3d=setting
   for mode in ["original","revised"]:
    shader.code=old if mode=="original" else revised
    for i in 3: await RenderingServer.frame_post_draw
    await snap(mode+str(setting))
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
