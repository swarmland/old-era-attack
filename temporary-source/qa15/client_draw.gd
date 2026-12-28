extends SceneTree

# Exercise the real graphics driver. Headless tests cannot catch shader link failures.
# Leave the simulation in control of every seat and never save frames.
const Match=preload("res://match.gd")
const View=preload("res://team_view.gd")
const Stream=preload("res://state_stream.gd")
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
 g.preview_spell()
 g.world.render(g.sim,slot,dt)
 g.hud.refresh_frame()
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

func soak(seconds):
 var g=game
 g.set_graphics(3)
 var host=Match.new()
 host.Bots.draft(host,0)
 var team=View.new()
 var channel=Stream.new()
 var tick=0
 var last=-1
 var begin=Time.get_ticks_usec()
 var prev_time=begin
 var report=30.
 var acc=0.
 var times=[]
 var frames=0
 while not failed:
  var now=Time.get_ticks_usec()
  var elapsed=(now-begin)*.000001
  if elapsed>=seconds or g.sim.winner>=0: break
  var dt=clampf((now-prev_time)*.000001,.001,.1)
  prev_time=now
  var slot=(int(report/30.)-1)%4
  acc+=dt*4.6
  while (acc>=.1 or tick==0) and host.winner<0:
   acc-=.1
   for i in 2:
    host.tick(.05)
    tick+=1
    if host.winner>=0: break
   var state=team.build(host,0,host.effects)
   channel.advance(state,state.effects,tick)
   host.effects.clear()
   if tick%194 in [32,34,36] and host.winner<0: continue
   if not Stream.install(g.sim,slot,last,channel.frame(state,state.effects,last),host.rallies[0].duplicate(true)):
    push_error("Install at "+str(tick))
    failed=true
    return
   last=tick
  g.elapsed=elapsed
  g.world.adapt(dt)
  await draw(slot,dt)
  g.sim.effects.clear()
  times.append((Time.get_ticks_usec()-now)*.001)
  frames+=1
  if elapsed>=report:
   print("Client tick ",last," match ",g.sim.clock)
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
 game.hud.visible=true
 RenderingServer.render_loop_enabled=false
 var args=OS.get_cmdline_user_args()
 if not args.is_empty() and int(args[0])>0:
  await soak(int(args[0]))
 else:
  await smoke()
 RenderingServer.render_loop_enabled=true
 game.queue_free()
 await process_frame
 if not failed: print("Graphics checks complete")
 quit(1 if failed else 0)
