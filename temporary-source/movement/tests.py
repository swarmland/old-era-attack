from edit import edit
edit('test_motion.gd',(' check_channels(world)',' check_channels(world)\n check_company(world)'),('func check_falls(game,actor):','''func check_company(world):
 var dt=1./60.
 var king=world.Gait.new()
 world.add_child(king)
 king.assemble(world,"king0",3)
 var crown={k="king",hit=0.,wait=0.,captures=2}
 king.pose(crown,Vector3.ZERO,dt,null)
 var model=king.champion_rig
 var hand=model.bones.LeftHand
 var low=model.rig.get_bone_global_pose(hand).origin.y
 check(king.action==0.,"Loading an existing kingdom skips earlier captures")
 crown.captures+=1
 for tick in 25: king.pose(crown,Vector3.ZERO,dt,null)
 check(model.rig.get_bone_global_pose(hand).origin.y>low+.36,"King salutes a newly secured site")
 for tick in 56: king.pose(crown,Vector3.ZERO,dt,null)
 check(king.action==0. and king.position==Vector3.ZERO,"King settles in place without repeating the salute")
 king.free()
 var worker=world.Gait.new()
 world.add_child(worker)
 worker.assemble(world,"villager0",9)
 var job={k="villager",hit=0.,wait=0.,directive={verb=preload("res://rts.gd").BUILD}}
 var strokes=0
 for tick in 120:
  var before=worker.strike
  worker.pose(job,Vector3.ZERO,dt,null)
  if worker.strike>.85 and before<=.85: strokes+=1
 check(strokes>=2,"Construction repeats while the builder is on site")
 job.erase("directive")
 job.cargo=10
 for tick in 30: worker.pose(job,Vector3.BACK*.044,dt,null)
 check(worker.work==0. and worker.burden==1.,"Delivery replaces building with a load-bearing gait")
 worker.free()
 for kind in ["soldier","cavalry","archer"]:
  var a=world.Gait.new()
  var b=world.Gait.new()
  world.add_child(a)
  world.add_child(b)
  var key=kind+"0"
  a.assemble(world,key,14)
  b.assemble(world,key,14)
  var state={k=kind,hit=0.,wait=0.}
  var batched=true
  for tick in 80:
   state.wait=.65 if tick==61 else maxf(0.,state.wait-dt)
   var delta=Vector3.BACK*.064
   a.pose(state,delta,dt,null)
   if tick<79:
    world.formation.start()
    batched=batched and world.formation.add(key,b,state,delta,dt)
   else: b.pose(state,delta,dt,null)
  var am=a.champion_rig
  var bm=b.champion_rig
  var ankle=am.bones.RightFoot
  check(batched and is_equal_approx(a.strike,b.strike) and a.action>0.,kind+" preserves attack timing across detail changes")
  check(am.rig.get_bone_global_pose(ankle).is_equal_approx(bm.rig.get_bone_global_pose(ankle)),kind+" feet match after a distant march")
  if am.steed: check(is_equal_approx(am.steed.bounce,bm.steed.bounce),"Rider and mount stay on the same beat")
  a.free()
  b.free()
 world.formation.start()
 world.formation.finish()

func check_falls(game,actor):'''))
