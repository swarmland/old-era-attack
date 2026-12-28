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
  ["first",1,Vector2(27.,9.),-.197,0.,33.],
  ["hero",2,Vector2(27.,9.),-.1,0.,33.],
  ["army",3,Vector2(27.,9.),-.1,0.,19.]]
 for scene in shots:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p+Vector2(-1.,5.4) if key=="first" else p
  m.u[g.me].goal=p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p-Vector2(0,2.)
  g.zoom=scene[5]
  g.hud.visible=key=="orders"
  var troops=[]
  if true:
   var works=m.spawn("foundation",0,p+Vector2(-3,-2))
   works.blueprint="armory"
   works.duration=10.
   works.progress=.51
   var worker=m.spawn("villager",0,p+Vector2(-2.,.65))
   worker.directive={verb=g.RTS.BUILD,p=works.p,target=works.id}
   g.RTS.construct(m,worker,worker.directive,.016,2.)
   m.spawn("stable",0,p+Vector2(4,-3))
  for j in 26:
   g.camera(.016)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  for b in m.u.values():
   if b.k=="foundation" and b.p==p+Vector2(-3,-2):
    var n=g.world.models[b.id]
    print("SITE ",n.global_transform," ",n.mesh.get_aabb()," ",n.get_node("Scaffold").global_transform," ",n.get_node("Scaffold").mesh.get_aabb())
  var stages={.55:"frame",.63:"eaves",.73:"tile",.86:"ridge",.96:"clear",1.:"done"}
  for stage in stages:
   for b in m.u.values():
    if b.k=="foundation" and b.p==p+Vector2(-3,-2): b.progress=stage
   for i in 6:
    m.clock+=.04
    g.world.render(m,g.me,.04)
   print("STAGE ",key," ",stage)
   await snap(key+stages[stage])
 g.queue_free()
 for i in 3: await get_tree().process_frame
 get_tree().quit()
