extends SceneTree

# Real-time, local bot matches. Use one explicit presentation per simulation
# tick so the same camera tour works with minimized and visible windows.
const PERIOD=600
const DT=.05
var samples=[]
var total=0
var worst=0
var path=""
var log_file:FileAccess
var started=0

func _initialize(): run.call_deferred()

func begin(g):
 g.pick=0
 g.start("solo",false)
 g.sim.humans.clear()
 g.address.visible=false
 g.world.showcase(-1,0,0.,0)

func camera(g,role,frame):
 g.me=role
 var a=g.sim.u[role]
 if role==3:
  g.zoom=42.+21.*sin(frame*.012)
  g.focus=g.sim.u[0].p if (frame/(4*PERIOD))%2==0 else a.p
 elif role==1:
  g.yaw=-a.face+PI+.3*sin(.013*frame)
  g.pitch=-.08+.075*sin(.03*frame)
 else: g.hero_distance=17.+6.*sin(.01*frame)
 g.camera(DT)

func capture(frame,cost,role):
 var tick=frame%PERIOD
 var regular=tick in [119,449]
 if regular or (cost>worst and tick>40 and cost>75000):
  var key="%05d"%frame if regular else "slow%d"%role
  var image=root.get_texture().get_image()
  if image.save_jpg(path+key+".jpg",.91)!=OK: return false
  worst=maxi(worst,cost)
 return true

func report(g,round_id,frames):
 samples.sort()
 var seconds=(Time.get_ticks_msec()-started)*.001
 var calls=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
 var tris=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
 var objects=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
 var mb=OS.get_static_memory_usage()/1048576.
 var mean=total*.001/samples.size()
 var p95=samples[ceili(.95*samples.size())-1]*.001
 var line="%.2f,%d,%.1f,%d,%d,%d,%.3f,%.3f,%.3f,%d,%d,%d,%.1f"%[
  seconds,round_id,g.sim.clock,g.me,g.world.detail,frames,mean,p95,samples[-1]*.001,calls,tris,objects,mb]
 log_file.store_line(line)
 log_file.flush()
 print(line)
 total=0
 samples.clear()

func run():
 var args=OS.get_cmdline_user_args()
 if args.size()!=3 or not args[0].is_valid_identifier() or not args[1].is_valid_int() or int(args[1])<=0 or args[2] not in ["0","1","2","3"]:
  push_error("Expected a new run name, positive seconds and a preset from 0 through 3")
  quit(1)
  return
 path="res://.tmp/visual/"+args[0]+"/"
 if FileAccess.file_exists(path+"frames.csv") or DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))!=OK:
  push_error("Choose a new output directory")
  quit(1)
  return
 log_file=FileAccess.open(path+"frames.csv",FileAccess.WRITE)
 if not log_file:
  quit(1)
  return
 log_file.store_line("seconds,round,game_seconds,role,level,frames,mean_ms,p95_ms,max_ms,draws,primitives,objects,static_MB")
 var duration=int(args[1])
 RenderingServer.render_loop_enabled=false
 Engine.max_fps=20
 seed(111)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 begin(g)
 g.set_graphics(int(args[2]))
 g.sound.muted=true
 var count=0
 var round_id=0
 started=Time.get_ticks_msec()
 while Time.get_ticks_msec()-started<duration*1000:
  var role=(count/PERIOD)%4
  if g.sim.winner>=0:
   print("End ",g.sim.clock," winner ",g.sim.winner)
   g.reset()
   begin(g)
   round_id+=1
  g.elapsed+=DT
  g.sim.tick(DT)
  var start=Time.get_ticks_usec()
  camera(g,role,count)
  g.world.render(g.sim,role,DT)
  g.hud.queue_redraw()
  RenderingServer.force_draw(true,DT)
  var cost=Time.get_ticks_usec()-start
  total+=cost
  samples.append(cost)
  if not capture(count,cost,role):
   quit(1)
   return
  count+=1
  if count%PERIOD==0: report(g,round_id,count)
  await process_frame
 if samples.size(): report(g,round_id,count)
 log_file.close()
 print("Completed ",count," frames in ",(Time.get_ticks_msec()-started)*.001,"s")
 g.queue_free()
 await process_frame
 quit()
