extends SceneTree
const Match=preload("res://match.gd")
const Stream=preload("res://state_stream.gd")
const View=preload("res://team_view.gd")
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.pick=0
 g.start("solo",false)
 var hud=g.hud
 var start=Time.get_ticks_msec()
 seed(17035)
 var sim=Match.new()
 var streams=[Stream.new(),Stream.new()]
 var clients=[Match.new(),Match.new()]
 var view=View.new()
 var counts=[0,0,0,0,0,0,0,0]
 var last=[-1,-1]
 var full=0
 var n=0
 var deaths=0
 while sim.clock<4200. and sim.winner<0:
  for j in 4:
   sim.tick(.05)
   sim.effects.clear()
   if sim.winner>=0: break
  var slot=(n/20)%8
  var side=slot/4
  var snapshot=view.build(sim,side,[])
  var stream=streams[side]
  stream.advance(snapshot,[],n)
  var data=stream.frame(snapshot,[],-1 if n%73==0 else last[side])
  if not Stream.install(clients[side],slot,last[side],data,sim.rallies[side]):
   push_error("Rejected at sample "+str(n))
   quit(2)
   return
  if data[0]==-1: full+=1
  last[side]=n
  counts[slot]+=1
  g.me=slot
  g.side=side
  g.sim=clients[side]
  var a=g.sim.u[slot]
  if a.hp<=0: deaths+=1
  g.focus=a.p
  g.camera(.05)
  g.world.render(g.sim,slot,.05)
  g.elapsed=g.sim.clock
  hud.compact=(n/160)%2==0
  var i=n%20
  g.eagle=a.role==1 and i>=16
  g.build_open=i in [1,2] and a.role!=3
  hud.armory_slot=(n/20)%9
  g.roster=i==4
  g.options=i==5
  hud.atlas.expanded=i in [7,8]
  hud.atlas.water_view=i==8
  hud.city.opened=a.role==3 and i==6
  if a.role==3 and i in [1,2,3]: hud.tools.page=i
  hud.queue_redraw()
  await process_frame
  await process_frame
  if n%800==0:print("UI ",n," sim ",roundi(sim.clock)," wall ",(Time.get_ticks_msec()-start)/1000.," objs ",Performance.get_monitor(Performance.OBJECT_COUNT)," full ",full," down ",deaths)
  n+=1
 print("DONE ",n," winner ",sim.winner," seat samples ",counts," full ",full," down ",deaths)
 g.queue_free()
 await process_frame
 await process_frame
 quit()
