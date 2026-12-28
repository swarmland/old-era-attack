extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=2
 g.start("solo",false)
 var terrain=g.world.arcana
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 var group=[]
 for i in 16:
  var a=g.world.Gait.new()
  g.world.add_child(a)
  a.assemble(g.world,"soldier0" if i%2 else "archer0",i+20)
  var point=Vector2.from_angle(i*.3927)*(3.+i*.35)
  a.position=Vector3(point.x,terrain.height(point),point.y)
  a.rotation.y=i*1.17
  group.append(a)
 var runs=[]
 for trial in 7:
  var elapsed=0
  for frame in 50:
   for a in group:
    var model=a.champion_rig
    a.breath_time+=.016
    model.balance_grade(a,terrain)
    model.animate(a,null,0.)
    var start=Time.get_ticks_usec()
    model.follow_ground(a,terrain)
    elapsed+=Time.get_ticks_usec()-start
  runs.append(elapsed/50.)
 runs.sort()
 print("16 poses usec median ",runs[3]," runs ",runs)
 g.queue_free()
 await process_frame
 quit()
