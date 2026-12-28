extends SceneTree
func _initialize(): play.call_deferred()
var g
func snap(key):
 print("SHOT ",key)
 await process_frame
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 for role in [2]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  g.address.hide()
  g.world.showcase(-1,0,0.,0)
  g.hud.visible=role==3
  g.pitch=-.119
  g.yaw=-PI*.5+.19
  var m=g.sim
  var p=Vector2(36.,-5.)
  g.focus=p
  g.zoom=26.
  m.u[1].p=p+Vector2(-9.,2.)
  m.u[1].goal=m.u[1].p
  m.u[3].p=p+Vector2(-6.,4.)
  m.u[3].goal=m.u[3].p
  m.u[2].p=p+Vector2(-5.8,1.6)
  m.u[2].goal=m.u[2].p
  var horse=m.spawn("cavalry",1,p)
  var guard=m.spawn("soldier",1,p+Vector2(1.1,-1.4))
  var friend=m.spawn("soldier",0,p+Vector2(-2.65,-.1))
  var wing=m.spawn("archer",1,p+Vector2(3.8,-1.))
  for j in 3:
   var allied=m.spawn("soldier",0,p+Vector2(-4.,j*1.55-2.7))
   allied.face=PI*.5
   g.squad_ui.ids.append(allied.id)
  var accepted=g.RTS.order(m,3,g.squad_ui.ids,g.RTS.MARCH,p+Vector2(7.,-1.))
  print("MARCH ",accepted)
  for uid in g.squad_ui.ids: print("GOAL ",m.u[uid].directive.p)
  for troop in [horse,guard,friend,wing]:
   troop.face=-PI*.5 if troop.t==1 else PI*.5
  for i in 12:
   g.camera(.016)
   g.world.render(m,g.me,.016)
  m.u[2].ranks[1]=1
  m.command(2,1,horse.p)
  print("caster ",m.u[2].lineage," pending ",m.strikes.size()," horse ",horse.hp," soldier ",guard.hp)
  var times={11:"windup",15:"reaction",49:"clash"}
  for i in 50:
   if i>0:
    m.tick(g.TICK_SECONDS)
    g.camera(g.TICK_SECONDS)
    g.world.render(m,g.me,g.TICK_SECONDS)
    m.effects.clear()
   if i>=38:
    for uid in [friend.id]+Array(g.squad_ui.ids):
     var n=g.world.models.get(uid)
     if not n: continue
     var c=n.champion_rig
     var point=g.world.cam.unproject_position(n.position)
     var feet=[]
     for key in ["LeftFoot","RightFoot","LeftToeBase","RightToeBase"]:
      var b=c.bones[key]
      feet.append(snappedf((c.rig.global_transform*c.rig.get_bone_global_pose(b).origin).y-c.rig.get_bone_global_rest(b).origin.y*n.scale.y,.001))
     print("GAIT ",i," ",uid," ",point," ",n.position.y," ",feet," ",n.buckle," ",n.hit_time," ",n.pace)
   if i in times:
    print("TIME ",m.clock," horse ",horse.hp," soldier ",guard.hp," ally ",friend.hp," pending ",m.strikes.size())
    g.hud.queue_redraw()
    var ages=g.world.impacts.prints.map(func(step): return g.world.impacts.print_clock-step.start)
    print("PRINTS ",ages.size()," recent ",ages.filter(func(age): return age<.87).size())
    print("FX ",g.world.impacts.sparks.visible_instance_count," marks ",g.world.impacts.scars.size())
    await snap(["","first","hero","army"][role]+times[i])
 # Let deferred scene deletions and the renderer finish before WASM exits.
 g.queue_free()
 for i in 3:
  await process_frame
 quit()
