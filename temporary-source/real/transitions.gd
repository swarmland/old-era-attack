extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 var failed=false
 for role in [1,2,3]:
  if g.me>=0: g.reset()
  g.pick=role
  g.start("solo",false)
  var m=g.sim
  var p=Vector2(36.,2.)
  m.u[g.me].p=p
  m.u[g.me].goal=p
  g.focus=p
  g.zoom=25.
  g.yaw=0.
  g.pitch=-.2
  var cavalry=m.spawn("cavalry",0,p+Vector2(.35,-2.))
  m.crowns[0].summit={p=p+Vector2(.35,-8.),ends=30.}
  var last=[]
  var moves=[]
  var angles=[]
  var events=0
  var still=0.
  var dt=1./60.
  for i in 330:
   m.clock+=dt
   if (i>=40 and i<100) or (i>=180 and i<260):
    m.walk(cavalry,cavalry.p+Vector2(0.,-1.),dt,3.2)
   g.camera(dt)
   g.world.render(m,g.me,dt)
   if not g.world.models.has(cavalry.id):
    print("MISSING ",role," ",i)
    failed=true
    break
   var actor=g.world.models[cavalry.id]
   var mount=actor.champion_rig.steed
   var frame=[]
   events+=g.world.hoof_steps.size()
   for j in 4:
    var foot=mount.hooves[j]
    var pose=mount.rig.global_transform*mount.rig.get_bone_global_pose(foot)
    var knee=mount.rig.get_bone_parent(mount.rig.get_bone_parent(foot))
    var bend=mount.rig.get_bone_pose_rotation(knee)
    if last:
     var move=last[j][0].distance_to(pose.origin)
     var turn=rad_to_deg(last[j][1].angle_to(bend))
     if i>29:
      moves.append(move)
      angles.append(turn)
      if move>.19 or turn>24.: print("JUMP ",role," ",i," ",j," ",move," ",turn," pace ",actor.pace)
     if i>=165 and i<180 or i>=320: still=maxf(still,move)
    frame.append([pose.origin,bend])
   last=frame
  if not moves: continue
  moves.sort()
  angles.sort()
  print("VIEW ",role," hoof events ",events," intervals ",moves.size()," displacement p95/max m ",moves[int(.95*moves.size())]," ",moves.back()," knee p95/max degrees ",angles[int(.95*angles.size())]," ",angles.back()," stationary drift m ",still)
 g.queue_free()
 await process_frame
 quit(int(failed))
