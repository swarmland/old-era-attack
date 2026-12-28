extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 for role in [1,0,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  var m=g.sim
  var p=Vector2(33.,-2.)
  m.u[g.me].p=p+Vector2(-7.,-.45) if role==1 else p
  m.u[g.me].goal=m.u[g.me].p
  g.focus=p
  g.zoom=26.
  g.yaw=-PI*.5 if role==1 else 0.
  g.pitch=.086 if role==1 else -.1
  var troops=[]
  for i in 16:
   var point=p+Vector2((1. if i%2 else -1.)*(1.2+2.*(i/8)),(i/2%4-2)*1.87)
   troops.append(m.spawn("cavalry" if i<8 else "soldier",i%2,point))
  for stage in ["flat","rise","stand","march","halt","expire"]:
   var steps=[0,0]
   var speed=0.
   var slide=0.
   var delta_phase=0.
   if stage=="rise": m.crowns[0].summit={p=p+Vector2(1.,-4.),ends=30.}
   if stage=="expire": m.crowns[0].erase("summit")
   for j in 22:
    if stage=="march":
     for b in troops: m.walk(b,b.p+Vector2(2.5,-5.),.04,3.3 if b.k=="cavalry" else 2.1)
    m.clock+=.04
    var previous=[]
    if stage!="flat":
     for b in troops: previous.append(g.world.models[b.id].phase)
    g.camera(.04)
    g.world.render(m,g.me,.04)
    if stage in ["rise","expire"] and j in [0,1,5,11,21]:
     var worst=[0.,0.]
     var visible=[0,0]
     for b in troops:
      var n=g.world.models[b.id]
      if not n.visible and not n.has_meta("instanced"): continue
      var k=0 if b.k=="cavalry" else 1
      visible[k]+=1
      var spot=Vector2(n.position.x,n.position.z)
      var height=g.world.arcana.height(spot)
      worst[k]=maxf(worst[k],absf(n.position.y-height))
     print("DELTA ",role," ",stage," ",j," ",worst," ",visible)
    steps[0]+=g.world.troop_steps.size()
    steps[1]+=g.world.hoof_steps.size()
    for i in troops.size():
     var b=troops[i]
     var actor=g.world.models[b.id]
     if previous: delta_phase=maxf(delta_phase,absf(angle_difference(previous[i],actor.phase)))
     speed=maxf(speed,actor.pace)
     if j==21: slide=maxf(slide,Vector2(actor.position.x,actor.position.z).distance_to(b.p))
   print("ROLE ",role," ",stage," contacts ",steps," pace ",speed," max_phase ",delta_phase," separation ",slide)
 g.queue_free()
 await process_frame
 quit()
