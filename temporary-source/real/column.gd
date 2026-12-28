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
  ["hero",0,Vector2(33.,-2.),-.1,0.,33.],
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
  m.u[g.me].p=p+Vector2(-7.,-.45) if key=="first" else p
  m.u[g.me].goal=m.u[g.me].p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false
  var troops=[]
  for i in 16:
   var side=i%2
   var point=p+Vector2((1. if side else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   troops.append(m.spawn("cavalry" if i<8 else "soldier",side,point))
  m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  await snap(key+"crest")
  m.crowns[0].summit.p=p+Vector2(-3.,1.5)
  for j in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  await snap(key+"bank")
  var goals=[]
  for troop in troops: goals.append(troop.p+Vector2(2.5,-5.))
  for j in 18:
   for i in troops.size(): m.walk(troops[i],goals[i],.04,3.3 if troops[i].k=="cavalry" else 2.1)
   m.clock+=.04
   g.camera(.04)
   g.world.render(m,g.me,.04)
   if j==7: await snap(key+"turn")
  print("MARCH ",key," ",troops[0].p," ",troops[1].p," ",m.clock)
  await snap(key+"march")
  if key=="army":
   g.zoom=44.
   for j in 5:
    g.camera(.016)
    g.world.render(m,g.me,.016)
   print("BATCH ",g.world.models[troops[0].id].get_meta("instanced",false))
   await snap("armywide")
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
