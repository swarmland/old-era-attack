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
 for scene in [["first",1],["hero",2],["army",3]]:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.set_graphics(0)
  g.world.showcase(-1,0,0.,0)
  var m=g.sim
  for pos in [["yard",77.,2.,1.31,-.13,23.],["wall",83.,-3.,.46,.04,16.]]:
   var p=m.Fort.point(1,pos[1],pos[2])
   var key=scene[0]+pos[0]
   m.u[g.me].p=p
   m.u[g.me].goal=p
   g.pitch=pos[4]
   g.yaw=-pos[3]
   g.focus=m.Fort.point(1,84.,0.) if pos[0]=="yard" else p
   g.zoom=pos[5]
   g.hud.visible=false
   for j in 24:
    g.camera(.016)
    g.world.render(m,g.me,.016)
    m.effects.clear()
   print("LEVEL ",g.world.detail)
   print("VIEW ",key,g.world.cam.transform)
   await snap(key)
 g.queue_free()
 for i in 3: await get_tree().process_frame
 get_tree().quit()
