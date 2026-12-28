extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 for fps in [60,30,120]:
  if game.me>=0: game.reset()
  print("FPS ",fps)
  game.pick=2
  game.start("solo",false)
  var sim=game.sim
  var start=Vector2(36.,2.)
  sim.u[game.me].p=start
  sim.u[game.me].goal=start
  game.focus=start
  var rider=sim.spawn("cavalry",0,start+Vector2(.35,-2.))
  sim.crowns[0].summit={p=start+Vector2(.35,-8.),ends=30.}
  var last=[]
  var dt=1./fps
  for frame in 220*fps/60:
   sim.clock+=dt
   if frame>=fps and frame<148*fps/60: sim.walk(rider,rider.p+Vector2(0.,-1.),dt,3.2)
   game.camera(dt)
   game.world.render(sim,game.me,dt)
   var a=game.world.models[rider.id]
   var mount=a.champion_rig.steed
   var current=[]
   var slip=0.
   var low=100.
   var planted=0
   for i in 4:
    var foot=mount.sole_centre(mount.rig.global_transform,i)
    var p=Vector2(foot.x,foot.z)
    var depth=foot.y-game.world.arcana.support(p)
    low=minf(low,depth)
    if depth<.055:
     planted+=1
     if frame>0: slip=maxf(slip,p.distance_to(last[i]))
    current.append(p)
   print("POSE ",frame," ",a.pace," ",a.rotation.y," ",slip," ",low," ",planted)
   last=current
 game.queue_free()
 await process_frame
 quit()
