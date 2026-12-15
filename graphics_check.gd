extends SceneTree

# Exercise the real graphics driver. Headless tests cannot catch shader link failures.
# Leave the simulation in control of every seat and never save frames.
# Replay only one team's public snapshots. Drop a burst of three updates in
# every 97, forcing the next delta to use the last delivered baseline.
class ClientReplay:
 const Match=preload("res://match.gd")
 const View=preload("res://team_view.gd")
 const Stream=preload("res://state_stream.gd")
 var host=Match.new()
 var team=View.new()
 var channel=Stream.new()
 var tick=0
 var delivered=-1

 func _init():
  host.Bots.draft(host,0)

 func advance(sim,slot):
  for i in 2:
   host.tick(.05)
   tick+=1
   if host.winner>=0: break
  var state=team.build(host,0,host.effects)
  channel.advance(state,state.effects,tick)
  host.effects.clear()
  if tick%194 in [32,34,36] and host.winner<0: return true
  var frame=channel.frame(state,state.effects,delivered)
  if not Stream.install(sim,slot,delivered,frame,host.rallies[0].duplicate(true)):
   push_error("Client rejected snapshot at tick "+str(tick))
   return false
  delivered=tick
  return true

var game
var failed=false

func _initialize():
 run.call_deferred()

func draw(slot,dt):
 var g=game
 g.me=slot
 g.pick=slot
 var actor=g.sim.u[slot]
 g.focus=g.sim.u[0].p if slot==3 else actor.p
 g.zoom=48.
 g.yaw=actor.face+PI if slot==1 else 0.
 g.pitch=-.08
 g.following=true
 g.camera(dt)
 if g.hud.visible: g.preview_spell()
 g.world.render(g.sim,slot,dt)
 if g.hud.visible: g.hud.refresh_frame()
 await process_frame
 RenderingServer.force_draw(true,dt)
 if not g.world.cam.global_transform.is_finite() or Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)<1:
  push_error("No valid render for slot "+str(slot))
  failed=true

func smoke():
 var g=game
 g.sim.u[0].p=Vector2(-351,243)
 g.sim.u[1].p=Vector2(-392,244)
 g.sim.u[2].p=Vector2(0,-39)
 g.sim.clock=g.sim.Dragon.WAKE
 g.sim.Dragon.update(g.sim)
 g.sim.Dragon.provoke(g.sim)
 for level in [3,0,1,2,3]:
  g.set_graphics(level)
  for slot in 4:
   for j in 8: await draw(slot,1./60.)
  print("Checked ",g.GRAPHICS[level])

func soak(seconds,client):
 var replay=ClientReplay.new() if client else null
 var g=game
 g.set_graphics(3)
 var begin=Time.get_ticks_usec()
 var last=begin
 var report=30.
 var acc=0.
 var times=[]
 var frames=0
 while not failed:
  var now=Time.get_ticks_usec()
  var elapsed=(now-begin)*.000001
  if elapsed>=seconds or g.sim.winner>=0: break
  var dt=clampf((now-last)*.000001,.001,.1)
  last=now
  var slot=(int(report/30.)-1)%4
  if client:
   acc+=dt*4.6
   while (acc>=.1 or replay.tick==0) and replay.host.winner<0:
    acc-=.1
    if not replay.advance(g.sim,slot):
     failed=true
     return
  else:
   acc+=dt
   while acc>=g.TICK_SECONDS:
    acc-=g.TICK_SECONDS
    g.sim.tick(g.TICK_SECONDS)
  g.elapsed=elapsed
  g.world.adapt(dt)
  await draw(slot,dt)
  g.sim.effects.clear()
  times.append((Time.get_ticks_usec()-now)*.001)
  frames+=1
  if elapsed>=report:
   times.sort()
   var memory=Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.
   print("At %ds slot %d tier %d frames %d median %.2f p95 %.2f ms VRAM %.1f MB nodes %d orphan %d"%[
    report,slot,g.world.detail,frames,times[times.size()/2],times[int(.95*times.size())],
    memory,get_node_count(),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
   report+=30.
   times.clear()
 print("Rendered ",frames," frames through match second ",int(g.sim.clock)," winner ",g.sim.winner)

func run():
 if DisplayServer.get_name()=="headless":
  push_error("A display driver is required")
  quit(1)
  return
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_process_unhandled_input(false)
 game.pick=0
 game.start("solo",false)
 game.sim.humans.clear()
 game.world.showcase(-1,0,0.,0)
 game.hud.visible=false
 RenderingServer.render_loop_enabled=false
 var args=OS.get_cmdline_user_args()
 if not args.is_empty() and int(args[0])>0:
  game.hud.visible="--client" in args
  await soak(int(args[0]),game.hud.visible)
 else:
  await smoke()
 RenderingServer.render_loop_enabled=true
 game.queue_free()
 await process_frame
 if not failed: print("Graphics checks complete")
 quit(1 if failed else 0)
