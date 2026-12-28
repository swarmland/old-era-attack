extends SceneTree
var g
func _initialize(): play.call_deferred()
func play():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.start("solo",false)
 g.address.hide()
 g.world.showcase(-1,0,0.,0)
 g.hud.visible=false
 var m=g.sim
 var p=Vector2(36.,-5.)
 m.u[2].p=p+Vector2(-2.8,2.2)
 m.u[2].goal=m.u[2].p
 var horse=m.spawn("cavalry",1,p)
 var guard=m.spawn("soldier",1,p+Vector2(1.1,-1.4))
 var friend=m.spawn("soldier",0,p+Vector2(-2.65,-.1))
 var wing=m.spawn("archer",1,p+Vector2(3.8,-1.))
 for troop in [horse,guard,friend,wing]:
  troop.face=-PI*.5 if troop.t==1 else PI*.5
 for i in 12:
  g.camera(.016)
  g.world.render(m,g.me,.016)
 m.u[2].ranks[1]=1
 m.command(2,1,horse.p)
 print("caster ",m.u[2].lineage," pending ",m.strikes.size()," horse ",horse.hp," soldier ",guard.hp)
 var times={0:"start",11:"windup",13:"burst",15:"reaction",18:"brace",23:"recover",32:"fight",49:"clash",79:"end"}
 for i in 80:
  if i>0:
   m.tick(g.TICK_SECONDS)
   g.camera(g.TICK_SECONDS)
   g.world.render(m,g.me,g.TICK_SECONDS)
   m.effects.clear()
  if i in times:
   print("TIME ",m.clock," horse ",horse.hp," soldier ",guard.hp," ally ",friend.hp," pending ",m.strikes.size())
   print("IDs horse ",horse.id," guard ",guard.id," archer ",wing.id)
   if g.world.models.has(guard.id):
    var guy=g.world.models[guard.id]
    print("guy ",guy.position," basis ",guy.basis.z," momentum ",guy.momentum)
   for entry in g.world.departures:
    var actor=entry.node
    var model=actor.champion_rig
    if model.steed: print("chest ",model.steed.global_transform*(Vector3.UP*1.14)," axis ",actor.basis.z)
    var head=model.rig.global_transform*model.rig.get_bone_global_pose(model.bones.Head).origin
    var hip=model.rig.global_transform*model.rig.get_bone_global_pose(model.bones.Hips).origin
    print("fallen ",entry.id," age ",m.clock-entry.at," head ",head," hips ",hip)
   await process_frame
 g.queue_free()
 await process_frame
 quit()
