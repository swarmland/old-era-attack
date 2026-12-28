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
  ["firstlane",1,Vector2(-11.,-.53),-.36,-PI/2,33.],
  ["firstwood",1,Vector2(-406.,244.),-.31,PI/2,33.],
  ["herolane",2,Vector2(-11.,0.),-.31,-PI/2,33.],
  ["herowood",2,Vector2(-410.,245.),-.31,-PI/2,33.],
  ["armylane",3,Vector2(-12.,0.),-.1,-PI/2,18.],
  ["armywood",3,Vector2(-406.,240.),-.1,-PI/2,22.]]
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
  await snap(key)
  if key=="orders":
   for i in 48:
    for troop in troops:
     troop.p+=Vector2(.056 if troop.t==0 else .083,.073 if troop.t==0 else -.068)
     troop.hit=maxf(0.,troop.hit-.04)
    m.clock+=.04
    g.world.render(m,g.me,.04)
   g.marker=0.
   await snap("after")
   m.clock=633.
   m.crowns[0].fort.ready=true
   var fort=m.crowns[1].fort
   m.u[fort.gate].hp=0.
   for guard in fort.watch: m.u[guard].hp=0.
   m.u[0].p=m.u[7].p
   m.hurt(m.u[0],m.u[7],999999.)
   print("final ",m.winner," king ",m.king_alive(1))
   g.play_effects()
   for age in [0.,.45,1.,1.5,1.7,2.5,3.2,4.8]:
    g.elapsed=g.result_time+age
    g.camera(.016)
    g.world.render(m,g.me,.016)
   await snap("ending")
 g.queue_free()
 await get_tree().process_frame
 get_tree().quit()
