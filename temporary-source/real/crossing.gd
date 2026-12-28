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
  ["first",1,Vector2(33.,-2.),.086,-PI*.5,33.],
  ["hero",0,Vector2(33.,-2.),-.22,0.,33.],
  ["army",3,Vector2(33.,-2.),-.1,0.,26.]]
 for scene in shots:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p+Vector2(-6.,-1.) if key=="first" else p+Vector2(.2,3.)
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false

  var ids=[]
  for i in 9:
   var point=p+Vector2(-8.-(i/3)*1.95,(i%3-1)*2.1)
   var unit=m.spawn(["cavalry","soldier","archer"][i/3],0,point)
   ids.append(unit.id)
  m.crowns[0].summit={p=p,ends=30.}
  var ok=g.RTS.order(m,3,ids,g.RTS.MARCH,p+Vector2(13.,0.))
  print("ORDER ",key," ",ok)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  for j in 81:
   m.tick(g.TICK_SECONDS)
   g.camera(g.TICK_SECONDS)
   g.world.render(m,g.me,g.TICK_SECONDS)
   m.effects.clear()
   if j in [19,49,79]:
    print("PROGRESS ",key," ",j," ",m.u[ids[0]].p," ",m.u[ids[4]].p," ",m.u[ids[8]].p)
    await snap(key+str(j))
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
