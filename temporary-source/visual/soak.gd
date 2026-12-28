extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var args=OS.get_cmdline_user_args()
 var path="res://.tmp/visual/"+args[0]+"/"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
 var duration=int(args[1])
 var preset=int(args[2])
 RenderingServer.render_loop_enabled=false
 Engine.max_fps=20
 seed(111)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=0
 g.start("solo",false)
 g.sim.humans.clear()
 g.set_graphics(preset)
 g.world.showcase(-1,0,0.,0)
 g.sound.muted=true
 g.hud.visible=true
 var origin=Time.get_ticks_msec()
 var times=[]
 var total=0
 var count=0
 var round_id=0
 var worst=0
 var log=FileAccess.open(path+"frames.csv",FileAccess.WRITE)
 log.store_line("seconds,round,game_seconds,role,level,frames,mean_ms,p95_ms,max_ms,draws,primitives,objects,static_MB")
 while Time.get_ticks_msec()-origin<duration*1000:
  var i=count%600
  var role=(count/600)%4
  if g.sim.winner>=0:
   print("End ",g.sim.clock," winner ",g.sim.winner)
   g.reset()
   g.pick=0
   g.start("solo",false)
   g.sim.humans.clear()
   round_id+=1
  g.me=role
  var a=g.sim.u[role]
  g.elapsed+=.05
  g.sim.tick(.05)
  if role==3:
   g.zoom=42.+21.*sin(count*.012)
   g.focus=g.sim.u[0].p if (count/2400)%2==0 else a.p
  elif role==1:
   g.yaw=-a.face+PI+.3*sin(.013*count)
   g.pitch=-.08+.075*sin(.03*count)
  else: g.hero_distance=17.+6.*sin(.01*count)
  var start=Time.get_ticks_usec()
  g.camera(.05)
  g.world.render(g.sim,role,.05)
  g.hud.queue_redraw()
  RenderingServer.force_draw(true,.05)
  var cost=Time.get_ticks_usec()-start
  total+=cost
  times.append(cost)
  if i==119 or i==449 or cost>worst and i>40 and cost>75000:
   var key="%05d"%count if i==119 or i==449 else "slow%d"%role
   var img=root.get_texture().get_image()
   img.save_jpg(path+key+".jpg",.91)
   worst=maxi(worst,cost)
  if i==599:
   times.sort()
   var sec=(Time.get_ticks_msec()-origin)*.001
   var calls=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
   var tris=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
   var mb=OS.get_static_memory_usage()/1048576.
   var line="%.2f,%d,%.1f,%d,%d,%d,%.3f,%.3f,%.3f,%d,%d,%d,%.1f"%[sec,round_id,g.sim.clock,role,g.world.detail,count+1,total/600000.,times[569]*.001,times[-1]*.001,calls,tris,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),mb]
   log.store_line(line)
   log.flush()
   print(line)
   total=0
   times.clear()
  count+=1
  await process_frame
 log.close()
 print("Completed ",count," frames in ",(Time.get_ticks_msec()-origin)*.001,"s")
 g.queue_free()
 await process_frame
 quit()
