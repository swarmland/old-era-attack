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
 for role in [3]:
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
  var fx=g.world.impacts
  for key in ["clean","impact","cool","recovery","expired","frost"]:
   if key=="impact": m.fx(p,p,Color.ORANGE,2.5)
   if key=="frost": fx.scorch(g.world,p,2.5,fx.Style.FROST)
   var advance={"clean":0,"impact":41,"cool":140,"recovery":320,"expired":100,"frost":12}[key]
   for i in advance:
    m.clock+=.04
    g.world.render(m,g.me,.04)
    m.effects.clear()
   print("AGE ",key," ",m.clock," ",fx.ground_marks.visible_instance_count," ",fx.clods.visible_instance_count," ",fx.bowls)
   await snap(key)
 g.queue_free()
 for i in 3: await get_tree().process_frame
 get_tree().quit()
