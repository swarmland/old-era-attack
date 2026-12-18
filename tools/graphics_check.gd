extends SceneTree

# Exercise the real graphics driver. Headless tests cannot catch shader link failures.
# Leave the simulation in control of every seat and never save frames.
# Replay only one team's public snapshots. Drop a burst of three updates in
# every 97, forcing the next delta to use the last delivered baseline.
class ClientReplay:
 const Match=preload("res://sim/match.gd")
 const View=preload("res://net/team_view.gd")
 const Stream=preload("res://net/state_stream.gd")
 var host=Match.new()
 var team=View.new()
 var channel=Stream.new()
 var tick=0
 var delivered=-1

 func _init(index=0):
  host.Bots.draft(host,index%host.Bots.LINEUPS.size())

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

# Godot can continue drawing after a failed canvas polygon or an exception
# in a HUD callback. Make the test process fail on those errors too.
class CheckLog extends Logger:
 var error=false
 func _log_error(_function:String,_file:String,_line:int,_code:String,_rationale:String,
   _editor_notify:bool,error_type:int,_backtraces:Array[ScriptBacktrace])->void:
  if error_type!=Logger.ERROR_TYPE_WARNING: error=true

var report_log=CheckLog.new()
var game
var failed=false
const Gait=preload("res://render/gait.gd")
var cycle=false
var frame_number=0

# Catch runaway transforms during long sessions without reading back the GPU.
func check_poses():
 for id in game.world.models:
  var actor=game.world.models[id]
  if not actor.visible: continue
  if not actor.transform.is_finite():
   push_error("Non-finite transform on actor %s frame %d"%[id,frame_number])
   failed=true
   return
  if not (actor is Gait): continue
  if not actor.champion_rig: continue
  # Include the props. A bad scale can distort the mesh long before
  # its hand socket moves outside the actor's bounds.
  for prop in actor.champion_rig.equipment:
   if not prop.visible: continue
   var scale=prop.basis.get_scale()
   if prop.transform.is_finite() and scale.length_squared()<16.: continue
   push_error("Invalid prop transform on actor %s frame %d"%[id,frame_number])
   failed=true
   return
  for socket in actor.arms+actor.feet:
   var relative=socket.global_position-actor.global_position
   if relative.is_finite() and relative.length_squared()<64.: continue
   push_error("Pose out of bounds: frame %d actor %s socket %s stride %f camera %s tier %d offset %s"%[
    frame_number,id,socket.name,actor.phase,game.world.cam.global_transform,game.world.detail,relative])
   failed=true
   return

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
 if cycle:
  g.hero_zoom=22.+13.*sin(g.elapsed*1.7)
  g.zoom=50.+33.*sin(g.elapsed*.97)
  g.yaw+=.82*sin(g.elapsed*.69)
  g.pitch+=.22*cos(g.elapsed*.41)
 g.camera(dt)
 if g.hud.visible: g.preview_spell()
 g.world.render(g.sim,slot,dt)
 if g.hud.visible: g.hud.refresh_frame()
 if report_log.error: failed=true
 frame_number+=1
 if cycle and frame_number%30==0: check_poses()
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
 var adaptive=not cycle or "adaptive" in OS.get_cmdline_user_args()
 var matches=0
 var begin=Time.get_ticks_usec()
 var last=begin
 var report=30.
 var acc=0.
 var times=[]
 var frames=0
 while not failed:
  var now=Time.get_ticks_usec()
  var elapsed=(now-begin)*.000001
  if elapsed>=seconds: break
  if g.sim.winner>=0:
   if not cycle: break
   matches+=1
   print("Complete match ",matches," winner ",g.sim.winner," sim time ",g.sim.clock)
   g.reset()
   g.pick=0
   g.start("solo",false)
   g.sim.humans.clear()
   g.sim.Bots.draft(g.sim,matches%g.sim.Bots.LINEUPS.size())
   g.world.showcase(-1,0,0.,0)
   if client: replay=ClientReplay.new(matches)
   acc=0.
   last=Time.get_ticks_usec()
   continue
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
  if adaptive: g.world.adapt(dt)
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

# Deterministic presentation stress. These actor transforms and event times
# are confined to this fixture, never used to drive an online match.
func route(seconds):
 var g=game
 var sim=g.sim
 var points=[Vector2(-389,239),Vector2(-353,244),Vector2(-16,-10),
  Vector2(-3.7,-8),Vector2(0,-37),Vector2(389,-239)]
 sim.clock=sim.Dragon.WAKE
 sim.Dragon.update(sim)
 sim.Dragon.provoke(sim)
 sim.Dragon.hatch(sim,2)
 var ferry=sim.spawn("transport",0,points[2])
 ferry.aboard=0
 ferry.heavy=false
 var guard=sim.u[0]
 var scout=sim.u[1]
 var mage=sim.u[2]
 var begin=Time.get_ticks_msec()
 var last=begin
 var segment=-1
 var beat=-1
 while not failed:
  var now=Time.get_ticks_msec()
  var t=(now-begin)*.001
  if t>=seconds: break
  var dt=clampf((now-last)*.001,.001,.1)
  last=now
  var index=int(t/12.)
  var phase=fmod(t,12.)
  var point=points[index%points.size()]
  if index!=segment:
   segment=index
   if index%points.size()==0:
    var lap=index/points.size()
    var tier=[2,0,1,3][lap%4]
    g.set_graphics(tier)
    # Shift each preset cycle so every hero appearance meets every tier.
    var rotation=lap+int(lap/4)
    guard.lineage=rotation%4
    scout.lineage=lap%3
    mage.lineage=(rotation+1)%4
    print("Route ",lap," frames ",frame_number," tier ",tier," VRAM MB ",
     Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.," nodes ",get_node_count()," orphan ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
  sim.clock=sim.Dragon.WAKE+t
  g.elapsed=t
  ferry.p=points[2]+Vector2.from_angle(.49*t)*4.
  ferry.face=-.49*t
  for id in sim.raid.brood:
   var young=sim.u[id]
   var angle=sim.clock*.68+young.phase
   young.p=sim.Dragon.DEN+Vector2.from_angle(angle)*6.
   young.face=PI-angle
   young.wait=1.6-fmod(t,1.6)
  guard.p=point+Vector2(-1.35,1.05*sin(t*1.82))
  guard.face=0.
  guard.guard_dir=Vector2.DOWN
  guard.guard_until=sim.clock+4.-phase if phase<4. else 0.
  guard.dance_until=sim.clock+9.-phase if phase>=5. and phase<9. else 0.
  mage.p=point+Vector2(1.35,.27*cos(t))
  mage.face=0.
  var end=3. if phase<5. else 9.
  var casting=phase<3. or (phase>=6. and phase<7.5)
  mage.spell={slot=3,action=3,q=point,duration=3.,ends=sim.Dragon.WAKE+index*12.+end,rad=0.} if casting else {}
  scout.p=point+Vector2(1.15*cos(t),5.1+.42*sin(t))
  scout.face=-PI
  scout.duck=smoothstep(.2,.51,phase)*(1.-smoothstep(1.4,1.7,phase))
  scout.crawl=smoothstep(3.,3.35,phase)*(1.-smoothstep(4.56,4.91,phase))
  scout.lift=maxf(0.,1.-pow((phase-7.36)/.36,2))
  scout.weapon=int(t/2.)%9
  scout.drawing=maxf(0.,.29-fmod(t,2.))
  scout.shot_at=sim.clock-fmod(t,.78)
  if int(t)!=beat:
   beat=int(t)
   sim.fx(point,point,[Color.ORANGE,Color.AQUAMARINE,Color("ae7aff")][beat%3],2.3)
   if index%points.size()==4: sim.fx(sim.Dragon.DEN,point,sim.Dragon.FIRE)
  await draw([1,0,2,3][int(phase/3.)],dt)
  sim.effects.clear()
 print("Route frames ",frame_number)

func run():
 if DisplayServer.get_name()=="headless":
  push_error("A display driver is required")
  quit(1)
  return
 OS.add_logger(report_log)
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_process_unhandled_input(false)
 game.pick=0
 game.start("solo",false)
 game.address.hide()
 game.sim.humans.clear()
 game.world.showcase(-1,0,0.,0)
 game.hud.visible=false
 RenderingServer.render_loop_enabled=false
 var args=OS.get_cmdline_user_args()
 if not args.is_empty() and int(args[0])>0:
  cycle="cycle" in args or "route" in args
  game.hud.visible=cycle or "--client" in args
  if "route" in args:
   game.sound.muted=true
   await route(int(args[0]))
  else: await soak(int(args[0]),"--client" in args)
 else:
  await smoke()
 RenderingServer.render_loop_enabled=true
 game.queue_free()
 await process_frame
 OS.remove_logger(report_log)
 failed=failed or report_log.error
 if not failed: print("Graphics checks complete")
 quit(1 if failed else 0)
