extends SceneTree
var g
func _initialize(): play.call_deferred()
func snap(key):
 for t in g.sim.u.values():
  if t.k not in ["cavalry","soldier"] or not g.world.models.has(t.id) or t.t!=1 or t.p.x>46. or t.p.x<33.:continue
  var a=g.world.models[t.id]
  if not a.visible:continue
  var c=a.champion_rig
  var head=c.rig.global_transform*c.rig.get_bone_global_pose(c.bones.Head).origin
  print("MEASURE ",key," ",t.id," ",t.k," hp ",t.hp,"/",t.cap," pos ",a.position," head ",head," rise ",c.steed.rise if c.steed else 0.," time ",a.hit_time," force ",a.impact_strength," direction ",Vector2(a.impact_side,a.impact_depth)," shadow ",c.mesh.cast_shadow," scale ",a.scale.x)
 await process_frame
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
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
    m.fx(p+Vector2(2,-2),p+Vector2(2,-2),Color.ORANGE,2.5)
    for target in troops:
     if target.t==1 and target.p.distance_to(p+Vector2(2,-2))<2.5: m.hurt(m.u[0],target,target.cap*.36)
   g.world.render(m,g.me,.016)
   m.effects.clear()
  await snap("hit")
  for i in 25:
   if i<71:
    for troop in troops:
     m.walk(troop,goals[troop.id],.04,3.3 if troop.k=="cavalry" else 2.1)
     troop.hit=maxf(0.,troop.hit-.04)
   m.clock+=.04
   g.world.render(m,g.me,.04)
   var ticks={3:"flight",11:"fall",22:"smoke",47:"settle",98:"char",198:"cool",249:"ending"}
   if i in ticks:
    print("STEP ",i," seconds ",.08+(i+1)*.04," marks ",g.world.impacts.clods.visible_instance_count," tracks ",g.world.impacts.prints.size())
    await snap(ticks[i])
 g.queue_free()
 await process_frame
 quit()
