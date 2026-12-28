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
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.fragments=world.arcana.fragments
 terrain.index_fragments()
 var old=preload("res://.tmp/real/before231/steed.gd").new()
 actor.add_child(old)
 old.build(actor.champion_rig.load_actor(world,"horse"),14)
 for setup in ["rest","march","slope"]:
  actor.position=Vector3.ZERO if setup!="slope" else Vector3(4.,0.,4.)
  actor.pace=0. if setup=="rest" else .83
  if setup=="slope": world.formation.align_mount(actor,terrain)
  for horse in [old,mount]:
   var times=[]
   for i in 1200:
    actor.phase=fposmod(i*.126,TAU)
    var start=Time.get_ticks_usec()
    horse.trot(actor,null)
    if setup=="slope": horse.plant(actor,terrain)
    if i>=100: times.append(Time.get_ticks_usec()-start)
   times.sort()
   print("COST ",setup," ",230 if horse==old else 236," median ",times[550]," p95 ",times[1045]," us")
 game.queue_free()
 await process_frame
 quit()
