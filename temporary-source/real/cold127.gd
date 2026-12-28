extends SceneTree
const Slope=preload("res://arcana_art.gd")

var failed=false
func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed=true
  push_error(label)

func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.pick=2
 game.start("solo",false)
 var world=game.world
 var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var mount=actor.champion_rig.steed
 var state={}
 for key in ["rig","body","joints","planted","hooves","rear_pivot","fore_pair","sole_frames"]: state[key]=mount.get(key)
 mount.set_script(load("res://.tmp/real/beforecache.gd"))
 for key in state: mount.set(key,state[key])
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.fragments=world.arcana.fragments
 terrain.index_fragments()
 var rig=mount.rig
 var first={}
 var worst=0.
 var elapsed=[]
 var problem=0
 var seed_pose=[]
 var changed=false
 for stage in 9:
  var p=Vector2(-5.104576,3.833853)
  actor.position=Vector3(p.x,0.,p.y)
  actor.rotation=Vector3(0.,5.186941,0.)
  if stage==1: actor.position.x+=1.5
  if stage==2: actor.rotation.y+=.5
  terrain.crowns=[{summit={p=Vector2(.3,.5) if stage==3 else Vector2.ZERO}}]
  terrain.show_fragments=stage!=4
  mount.lead=-.59621 if stage!=5 else .75
  actor.pace=.8 if stage==6 else 0.
  actor.hit_time=.16 if stage==7 else 1.
  actor.impact_strength=1.4 if stage==7 else 0.
  world.formation.align_mount(actor,terrain)
  for frame in 250:
   actor.breath_time+=.02
   mount.trot(actor,null)
   var start=Time.get_ticks_usec()
   mount.plant(actor,terrain)
   var delta=Time.get_ticks_usec()-start
   if frame>0 and stage!=6 and stage!=7: elapsed.append(delta)
   for i in 4:
    var foot=mount.hooves[i]
    var pose=rig.get_bone_global_pose(foot)
    if frame==0:
     first[foot]=pose
     if stage==0: seed_pose.append(pose)
     if stage==8 and not pose.is_equal_approx(seed_pose[i]): problem+=1
    else:
     worst=maxf(worst,pose.origin.distance_to(first[foot].origin))
     if not pose.is_equal_approx(first[foot]): problem+=1
    if frame==1: print("POSE ",stage," ",i," ",pose)
 elapsed.sort()
 print("COST n ",elapsed.size()," median us ",elapsed[elapsed.size()/2]," p95 ",elapsed[int(elapsed.size()*.95)]," worst drift ",worst," mismatches ",problem)
 game.queue_free()
 await process_frame
 quit()
