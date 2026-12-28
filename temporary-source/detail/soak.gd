extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=0
 g.start("solo",false)
 g.sim.humans.clear()
 var hud=g.hud
 var start=Time.get_ticks_msec()
 var n=0
 while g.sim.clock<4200. and g.sim.winner<0:
  for j in 10:
   g.sim.tick(.05)
   g.sim.effects.clear()
   if g.sim.winner>=0: break
  var slot=(n/15)%8
  g.me=slot
  g.side=slot/4
  var a=g.sim.u[slot]
  g.focus=a.p
  g.camera(.05)
  g.world.render(g.sim,slot,.05)
  g.elapsed=g.sim.clock
  hud.compact=(n/120)%2==0
  var i=n%15
  g.build_open=i in [1,2] and a.role!=3
  g.roster=i==4
  g.options=i==5
  hud.atlas.expanded=i==7
  if a.role==3 and i in [1,2]: hud.tools.page=hud.tools.TRAIN
  hud.queue_redraw()
  await process_frame
  await process_frame
  if n%120==0:print("UI cycle ",n," sim ",g.sim.clock," wall ",(Time.get_ticks_msec()-start)/1000.," objs ",Performance.get_monitor(Performance.OBJECT_COUNT))
  n+=1
 print("DONE ",n," winner ",g.sim.winner)
 g.queue_free()
 await process_frame
 await process_frame
 quit()
