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
  g.zoom=39.
  g.yaw=0.
  g.pitch=-.2
  var cavalry=m.spawn("cavalry",0,p+Vector2(2.,-5.))
  var infantry=m.spawn("soldier",0,p+Vector2(-2.,-5.))
  g.sound.enabled=true
  g.sound.muted=false
  g.sound.reset()
  g.camera(.016)
  g.world.render(m,g.me,.016)
  var steps=[0,0]
  var voices=0
  var batches=false
  for i in 48:
   m.clock+=.035
   for troop in [infantry,cavalry]:
    m.walk(troop,troop.p+Vector2(0.,-2.),.035,3.2)
   g.camera(.035)
   g.world.render(m,g.me,.035)
   steps[0]+=g.world.troop_steps.size()
   steps[1]+=g.world.hoof_steps.size()
   batches=g.world.models[cavalry.id].get_meta("instanced",false)
   g._play_march()
   voices=maxi(voices,g.sound.march_slots.count(1))
   if i%6==0: await process_frame
  print("role ",role," infantry and mounted ",steps," voices ",voices," batched ",batches)
  failed=failed or steps.min()<2 or voices<2
  m.hurt(m.u[7],infantry,infantry.cap*.36)
  m.hurt(m.u[7],cavalry,cavalry.cap*.36)
  var contacts=0
  var recovered=[0,0]
  var max_drop=0.
  for i in 60:
   m.clock+=.035
   for troop in [infantry,cavalry]:
    m.walk(troop,troop.p+Vector2(.12,-1.),.035,3.2)
    troop.hit=maxf(0.,troop.hit-.035)
   g.camera(.035)
   g.world.render(m,g.me,.035)
   if i in [0,2,17]:
    var impacts=g.world.impacts
    var styles=impacts.reactions.map(func(entry): return entry.style)
    styles.sort()
    print("role ",role," elapsed ",(i+1)*.035," styles ",styles," instances ",impacts.sparks.visible_instance_count)
    var expected=[2,3] if i<17 else []
    failed=failed or styles!=expected or impacts.sparks.visible_instance_count!=expected.size()
   var actor=g.world.models[infantry.id]
   max_drop=maxf(max_drop,actor.buckle)
   if i>=5 and i<=10:
    contacts+=g.world.troop_steps.size()+g.world.hoof_steps.size()
   if i>20:
    recovered[0]+=g.world.troop_steps.size()
    recovered[1]+=g.world.hoof_steps.size()
   if i%6==0: await process_frame
  print("role ",role," max buckle ",max_drop," mid-stagger steps ",contacts," resumed ",recovered)
  failed=failed or max_drop<.95 or contacts>0 or recovered.min()<1
 g.sound.muted=true
 await create_timer(.3).timeout
 g.queue_free()
 await process_frame
 quit(int(failed))
