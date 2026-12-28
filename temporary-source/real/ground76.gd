extends Node3D
var g
func _ready(): play.call_deferred()
func snap(key):
 for i in 3:
  await get_tree().process_frame
  await RenderingServer.frame_post_draw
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
 var shots=[["battle",0,Vector2(33.,-2.),-.1,0.,33.]]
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
  g.hud.visible=key=="orders"
  var troops=[]
  if key=="site":
   var works=m.spawn("foundation",0,p+Vector2(-3,-2))
   works.blueprint="armory"
   works.duration=10.
   works.progress=.51
   var worker=m.spawn("villager",0,p+Vector2(-2.,.65))
   worker.directive={verb=g.RTS.BUILD,p=works.p,target=works.id}
   g.RTS.construct(m,worker,worker.directive,.016,2.)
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
  for j in (26 if key=="site" else 12):
   g.camera(.016)
   if j==7 and key=="orders":
    m.fx(p+Vector2(2,-2),p+Vector2(2,-2),Color.ORANGE,2.5)
    for target in troops:
     if target.t==1 and target.p.distance_to(p+Vector2(2,-2))<2.5: m.hurt(m.u[0],target,target.cap*.36)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  if key=="first":
   for slot in g.world.view_model.relics.models:
    print("MODEL ",slot," loaded ",g.world.view_model.relics.models[slot]!=null)
  if key=="site": print("CHIPS ",g.world.impacts.shavings.size())
  if key=="orders": print("DEBRIS ",g.world.impacts.clods.visible_instance_count," CONTACTS ",g.world.impacts.sparks.visible_instance_count," DAMAGE ",g.world.impacts.reactions.map(func(entry): return entry.style))
  var contacts=g.world.formation.contacts
  print("contacts ",contacts.visible_instance_count," hooves ",g.world.formation.hoof_count)
  var saved=contacts.visible_instance_count
  await snap("original")
  contacts.visible_instance_count=0
  await snap("no_contacts")
  var grade=g.world.daylight.mesh.material
  grade.set_shader_parameter("suppress_ao",true)
  await snap("no_ao_contacts")
  contacts.visible_instance_count=saved
  await snap("no_ao")
  grade.set_shader_parameter("suppress_ao",false)
  await snap("restored")
 get_tree().quit()
