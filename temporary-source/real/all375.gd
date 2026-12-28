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
 await duels()
 await strike()
 var shots=[
  ["first",1,Vector2(-20.,-.5),-.085,-PI/2,33.],
  ["hero",2,Vector2(-7.,0.),-.19,-PI/2,33.],
  ["army",3,Vector2(-406.,240.),-.1,-PI/2,27.],
  ["site",2,Vector2(27.,9.),-.1,0.,33.],
  ["battle",0,Vector2(33.,-2.),-.1,0.,33.],
  ["orders",3,Vector2(33.,-2.),-.1,0.,26.]]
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

func duels():
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  seed(761)
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=false
  var m=g.sim
  var p=Vector2(35.,-1.25)
  g.focus=p
  g.zoom=21.
  g.pitch=-.114
  g.yaw=0.
  for i in [1,2,3]:
   m.u[i].p=p+[Vector2.ZERO,Vector2(0.,4.6),Vector2(-1.8,2.45),Vector2(-5.,3.)][i]
   m.u[i].goal=m.u[i].p
  for i in 8: m.spawn("soldier",0,Vector2(-54.,i))
  var a=m.spawn("soldier",0,p-Vector2(1.53,0.))
  var b=m.spawn("soldier",1,p+Vector2(1.53,0.))
  a.face=PI*.5
  b.face=-PI*.5
  var dt=1./60.
  var keys={5:"approach",88:"guard"}
  for j in range(-26,89):
   if j>=-12 and j<0:
    m.walk(a,b.p,dt,3.6)
    m.walk(b,a.p,dt,3.6)
   m.clock+=dt
   b.hit=maxf(0.,b.hit-dt)
   a.wait=maxf(0.,a.wait-dt)
   if j==0 or j==83:
    print("HIT ",a.p.distance_to(b.p)," range ",m.troop_stats(a)[2])
    m.basic_attack(a,b,m.troop_stats(a),false)
   g.camera(dt)
   g.world.render(m,g.me,dt)
   m.effects.clear()
   if j in keys:
    var actor=g.world.models[a.id]
    var victim=g.world.models[b.id]
    var sword=actor.champion_rig.equipment[0]
    var shield=victim.champion_rig.equipment[1]
    var tip=sword.global_transform*(Vector3.UP*sword.mesh.get_aabb().end.y)
    print("INSIDE ",shield.mesh.get_aabb().has_point(shield.to_local(tip)))
    print("PAIR ",role," ",j," ",a.p," ",b.p," hp ",b.hp," strike ",actor.strike," step ",victim.recovery_step," sparks ",g.world.impacts.sparks.visible_instance_count)
    await snap(["","first","hero","army"][role]+keys[j])

func strike():
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  seed(761)
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=role==3
  var m=g.sim
  var p=Vector2(36.,-5.)
  g.focus=p
  g.zoom=24.
  g.pitch=-.17
  g.yaw=0.
  m.u[1].p=p+Vector2(.3,6.5)
  m.u[1].goal=m.u[1].p
  m.u[3].p=p+Vector2(-6.,4.)
  m.u[3].goal=m.u[3].p
  m.u[2].p=p+Vector2(-1.6,2.6)
  m.u[2].goal=m.u[2].p
  var horse=m.spawn("cavalry",1,p)
  var guard=m.spawn("soldier",1,p+Vector2(1.1,-1.4))
  var friend=m.spawn("soldier",0,p+Vector2(-2.65,-.1))
  var wing=m.spawn("archer",1,p+Vector2(3.8,-1.))
  for j in 3:
   var allied=m.spawn("soldier",0,p+Vector2(-4.,j*1.55-2.7))
   allied.face=PI*.5
   if role==3: g.squad_ui.ids.append(allied.id)
   allied.directive={verb=g.RTS.MARCH,p=p+Vector2(7.,-1.),target=-1}
  for troop in [horse,guard,friend,wing]:
   troop.face=-PI*.5 if troop.t==1 else PI*.5
  for i in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  m.u[2].ranks[1]=1
  m.command(2,1,horse.p)
  print("caster ",m.u[2].lineage," pending ",m.strikes.size()," horse ",horse.hp," soldier ",guard.hp)
  var times={9:"before",14:"hit",19:"fall",37:"smoke",76:"scar"}
  for i in 77:
   if i>0:
    m.tick(g.TICK_SECONDS)
    g.camera(g.TICK_SECONDS)
    g.world.render(m,g.me,g.TICK_SECONDS)
    m.effects.clear()
   if i in times:
    print("TIME ",m.clock," horse ",horse.hp," soldier ",guard.hp," ally ",friend.hp," pending ",m.strikes.size())
    g.hud.queue_redraw()
    print("FX ",g.world.impacts.sparks.visible_instance_count," marks ",g.world.impacts.scars.size())
    await snap(["","first","hero","army"][role]+times[i])
 # Let deferred scene deletions and the renderer finish before WASM exits.
