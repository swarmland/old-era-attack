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
 var shots=[["orders",3,Vector2(33.,-2.),-.1,0.,17.]]
 for scene in shots:
  if g.me>=0: g.reset()
  g.pick=scene[1]
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  var p=scene[2]
  var key=scene[0]
  var m=g.sim
  m.u[g.me].p=p
  m.u[g.me].goal=p
  g.pitch=scene[3]
  g.yaw=scene[4]
  g.focus=p
  g.zoom=scene[5]
  g.hud.visible=false
  var troops=[]
  if key=="site":
   var works=m.spawn("foundation",0,p+Vector2(-3,-2))
   works.blueprint="armory"
   works.progress=.51
   var worker=m.spawn("villager",0,p+Vector2(-2.,1.))
   worker.directive={verb=g.RTS.BUILD,p=works.p,target=works.id}
   m.spawn("stable",0,p+Vector2(4,-3))
  if key in ["battle","orders"]:
   for i in 16:
    var side=i%2
    var point=p+Vector2((1. if side else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
    var troop=m.spawn("cavalry" if i<8 else "soldier",side,point)
    troops.append(troop)
    if side==0 and key=="orders":
     g.squad_ui.ids.append(troop.id)
     troop.directive={verb=g.RTS.MARCH,p=p+Vector2(4.,3.),target=-1}
   if key=="battle": m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
   g.marker=.5
   g.last_target=p+Vector2(4.,3.)
   g.marker_label="March"
  var goals={}
  for troop in troops:
   var offset=Vector2(4.,5.) if troop.t==0 else Vector2(6.,-5.)
   goals[troop.id]=troop.p+offset
  for j in 12:
   g.camera(.016)
   if j==7 and key=="orders":
    await snap("before")
    var sun=g.world.sun
    print("SHADOW ",sun.shadow_enabled," ",sun.directional_shadow_max_distance," ",sun.shadow_bias," ",sun.shadow_normal_bias," ",g.world.cam.far," ",g.world.cam.size)
    for troop in troops:
     var actor=g.world.models[troop.id]
     for body in actor.find_children("*","MeshInstance3D",true,false):
      body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    await snap("off")
    for troop in troops:
     var actor=g.world.models[troop.id]
     for body in actor.find_children("*","MeshInstance3D",true,false):
      body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    sun.shadow_bias=.018
    sun.shadow_normal_bias=.45
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.directional_shadow_max_distance=68.
    g.world.cam.far=112.
    await snap("tuned")
    sun.shadow_enabled=false
    await snap("ending")
    get_tree().quit()
    return
   g.world.render(m,g.me,.016)
